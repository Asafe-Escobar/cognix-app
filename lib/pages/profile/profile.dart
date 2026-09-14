import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/ai_usage.dart';
import '../../services/ai_usage_service.dart';
import 'widgets/profile_widgets.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
    required this.primaryDim,
    required this.userName,
  });

  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;
  final Color primaryDim;
  final String userName;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  AiUsage? _usage;
  bool _isLoadingUsage = true;
  bool _usageHasError = false;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadUsage();
  }

  Future<void> _loadUsage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final generation = ++_requestGeneration;
    setState(() {
      _usage = null;
      _isLoadingUsage = true;
      _usageHasError = false;
    });
    try {
      final usage = await AiUsageService.fetchForCurrentUser();
      if (!mounted ||
          generation != _requestGeneration ||
          FirebaseAuth.instance.currentUser?.uid != uid) {
        return;
      }
      setState(() {
        _usage = usage;
        _isLoadingUsage = false;
      });
    } catch (_) {
      if (!mounted ||
          generation != _requestGeneration ||
          FirebaseAuth.instance.currentUser?.uid != uid) {
        return;
      }
      setState(() {
        _usage = null;
        _isLoadingUsage = false;
        _usageHasError = true;
      });
    }
  }

  @override
  void dispose() {
    _requestGeneration++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProfileHeader(
            userName: widget.userName,
            level: 'ACADÉMICO AVANÇADO',
            questionsCount: '1500',
            studyHours: '45h',
            improvementPercentage: '78%',
            surfaceContainer: widget.surfaceContainer,
            onSurface: widget.onSurface,
            onSurfaceMuted: widget.onSurfaceMuted,
            primary: widget.primary,
            primaryDim: widget.primaryDim,
          ),
          const SizedBox(height: 20),
          ProfileAiUsageCard(
            usage: _usage,
            isLoading: _isLoadingUsage,
            hasError: _usageHasError,
            onRetry: _loadUsage,
            surfaceContainer: widget.surfaceContainer,
            onSurface: widget.onSurface,
            onSurfaceMuted: widget.onSurfaceMuted,
            primary: widget.primary,
          ),
          const SizedBox(height: 32),
          Column(
            children: [
              ProfileMenuItem(
                icon: Icons.description_rounded,
                title: 'Meus Planos',
                subtitle: 'Plano atual • Fatura',
                onTap: () {
                  Navigator.of(context).pushNamed('plan');
                },
                surfaceContainer: widget.surfaceContainer,
                onSurface: widget.onSurface,
                onSurfaceMuted: widget.onSurfaceMuted,
                primary: widget.primary,
              ),
              const SizedBox(height: 12),
              ProfileMenuItem(
                icon: Icons.trending_up_rounded,
                title: 'Desempenho Detalhado',
                subtitle: 'Análise completa',
                onTap: () {},
                surfaceContainer: widget.surfaceContainer,
                onSurface: widget.onSurface,
                onSurfaceMuted: widget.onSurfaceMuted,
                primary: widget.primary,
              ),
              const SizedBox(height: 12),
              ProfileMenuItem(
                icon: Icons.notifications_rounded,
                title: 'Configurações de Notificação',
                subtitle: 'Gerenciar alertas',
                onTap: () {},
                surfaceContainer: widget.surfaceContainer,
                onSurface: widget.onSurface,
                onSurfaceMuted: widget.onSurfaceMuted,
                primary: widget.primary,
              ),
              const SizedBox(height: 12),
              ProfileMenuItem(
                icon: Icons.help_rounded,
                title: 'Suporte & Ajuda',
                subtitle: 'Central de ajuda',
                onTap: () {},
                surfaceContainer: widget.surfaceContainer,
                onSurface: widget.onSurface,
                onSurfaceMuted: widget.onSurfaceMuted,
                primary: widget.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
