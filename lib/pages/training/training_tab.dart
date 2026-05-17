import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/enem_question.dart';
import '../../services/enem_service.dart';
import '../../services/training_preferences_service.dart';
import 'widgets/training_actions.dart';
import 'widgets/training_answer_option.dart';
import 'widgets/training_context_card.dart';
import 'widgets/training_header.dart';
import 'widgets/training_prompt_card.dart';
import 'widgets/training_tip_card.dart';

class TrainingTab extends StatefulWidget {
  const TrainingTab({
    super.key,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
  });

  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;

  @override
  State<TrainingTab> createState() => _TrainingTabState();
}

class _TrainingTabState extends State<TrainingTab> {
  int _questionCount = 10;
  bool _showTips = true;
  int _currentIndex = 0;
  String? _selectedAnswer;
  List<EnemQuestion> _questions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final count = await TrainingPreferencesService.getQuestionCount();
    final tips = await TrainingPreferencesService.getShowTips();
    if (mounted) setState(() { _questionCount = count; _showTips = tips; });
    await _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final qs = await EnemService.fetchQuestions(limit: _questionCount);
      if (!mounted) return;
      setState(() {
        _questions = qs;
        _currentIndex = 0;
        _selectedAnswer = null;
        _isLoading = false;
      });
      await TrainingPreferencesService.addViewedDiscipline(qs.first.discipline);
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _onSliderChanged(double value) {
    final count = value.toInt();
    setState(() => _questionCount = count);
    TrainingPreferencesService.saveQuestionCount(count);
  }

  void _onSliderChangeEnd(double value) => _fetchQuestions();

  void _onToggleTips(bool value) {
    setState(() => _showTips = value);
    TrainingPreferencesService.saveShowTips(value);
  }

  void _onSelectAnswer(String letter) => setState(() => _selectedAnswer = letter);

  void _onSubmit() {
    if (_currentIndex < _questions.length - 1) {
      setState(() { _currentIndex++; _selectedAnswer = null; });
      TrainingPreferencesService.addViewedDiscipline(
        _questions[_currentIndex].discipline,
      );
    } else {
      Navigator.pushNamed(context, 'results');
    }
  }

  void _onSkip() {
    if (_currentIndex < _questions.length - 1) {
      setState(() { _currentIndex++; _selectedAnswer = null; });
    } else {
      Navigator.pushNamed(context, 'results');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TrainingSettingsCard(
          surfaceContainer: widget.surfaceContainer,
          surfaceContainerHigh: widget.surfaceContainerHigh,
          onSurface: widget.onSurface,
          onSurfaceMuted: widget.onSurfaceMuted,
          primary: widget.primary,
          questionCount: _questionCount,
          showTips: _showTips,
          onSliderChanged: _onSliderChanged,
          onSliderChangeEnd: _onSliderChangeEnd,
          onToggleTips: _onToggleTips,
        ),
        Expanded(
          child: _isLoading
              ? _buildLoading()
              : _error != null
                  ? _buildError()
                  : _buildQuestion(),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: widget.primary, strokeWidth: 2.5),
          const SizedBox(height: 16),
          Text(
            'Carregando questões do ENEM...',
            style: GoogleFonts.inter(
              color: widget.onSurfaceMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    final msg = _error!.contains('SocketException') ||
            _error!.contains('Connection')
        ? 'Sem conexão com a internet.'
        : _error!.contains('429') || _error!.contains('Too Many')
            ? 'Limite de requisições atingido. Tente novamente.'
            : 'Não foi possível carregar as questões.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, color: widget.onSurfaceMuted, size: 48),
            const SizedBox(height: 16),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: widget.onSurfaceMuted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _fetchQuestions,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Tentar novamente',
                  style: GoogleFonts.plusJakartaSans(
                    color: widget.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final q = _questions[_currentIndex];
    final total = _questions.length;
    final discipline = q.discipline.toUpperCase();
    final headerTitle = '$discipline • QUESTÃO ${_currentIndex + 1}/$total';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
      children: [
        TrainingHeader(
          title: headerTitle,
          timeLabel: '${_currentIndex + 1}/$total',
          onSurface: widget.onSurface,
          onSurfaceMuted: widget.onSurfaceMuted,
          primary: widget.primary,
          surfaceContainerHigh: widget.surfaceContainerHigh,
        ),
        const SizedBox(height: 18),
        if (q.context != null && q.context!.trim().isNotEmpty) ...[
          TrainingContextCard(
            surfaceContainer: widget.surfaceContainer,
            onSurfaceMuted: widget.onSurfaceMuted,
            text: q.context,
          ),
          const SizedBox(height: 16),
        ],
        TrainingPromptCard(
          surfaceContainer: widget.surfaceContainer,
          onSurface: widget.onSurface,
          text: q.alternativesIntroduction,
        ),
        const SizedBox(height: 14),
        ...q.alternatives.map((alt) {
          final isSelected = _selectedAnswer == alt.letter;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TrainingAnswerOption(
              letter: alt.letter,
              text: alt.text,
              surfaceContainer: widget.surfaceContainer,
              surfaceContainerHigh: widget.surfaceContainerHigh,
              onSurfaceMuted: widget.onSurfaceMuted,
              onSurface: widget.onSurface,
              primary: widget.primary,
              selected: isSelected,
              onTap: () => _onSelectAnswer(alt.letter),
            ),
          );
        }),
        const SizedBox(height: 8),
        TrainingPrimaryButton(
          label: _currentIndex < total - 1 ? 'Próxima Questão' : 'Ver Resultado',
          primary: widget.primary,
          enabled: _selectedAnswer != null,
          onPressed: _onSubmit,
        ),
        const SizedBox(height: 10),
        TrainingGhostButton(
          label: 'Pular Questão',
          surfaceContainerHigh: widget.surfaceContainerHigh,
          onSurfaceMuted: widget.onSurfaceMuted,
          onPressed: _onSkip,
        ),
        if (_showTips) ...[
          const SizedBox(height: 16),
          TrainingTipCard(
            surfaceContainer: widget.surfaceContainer,
            onSurfaceMuted: widget.onSurfaceMuted,
            primary: widget.primary,
          ),
        ],
      ],
    );
  }
}

class _TrainingSettingsCard extends StatelessWidget {
  const _TrainingSettingsCard({
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
    required this.questionCount,
    required this.showTips,
    required this.onSliderChanged,
    required this.onSliderChangeEnd,
    required this.onToggleTips,
  });

  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;
  final int questionCount;
  final bool showTips;
  final ValueChanged<double> onSliderChanged;
  final ValueChanged<double> onSliderChangeEnd;
  final ValueChanged<bool> onToggleTips;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, color: primary, size: 16),
              const SizedBox(width: 6),
              Text(
                'CONFIGURAÇÕES DO TREINO',
                style: GoogleFonts.plusJakartaSans(
                  color: onSurfaceMuted,
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Questões:',
                style: GoogleFonts.inter(
                  color: onSurfaceMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$questionCount',
                style: GoogleFonts.plusJakartaSans(
                  color: primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: primary,
                    inactiveTrackColor: surfaceContainerHigh,
                    thumbColor: primary,
                    overlayColor: primary.withValues(alpha: 0.15),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                  ),
                  child: Slider(
                    min: 5,
                    max: 20,
                    divisions: 3,
                    value: questionCount.toDouble(),
                    onChanged: onSliderChanged,
                    onChangeEnd: onSliderChangeEnd,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mostrar dicas',
                style: GoogleFonts.inter(
                  color: onSurfaceMuted,
                  fontSize: 12,
                ),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: showTips,
                  onChanged: onToggleTips,
                  activeThumbColor: primary,
                  inactiveTrackColor: surfaceContainerHigh,
                  trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
