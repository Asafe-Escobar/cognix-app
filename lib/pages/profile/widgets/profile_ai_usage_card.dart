import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/ai_usage.dart';

class ProfileAiUsageCard extends StatelessWidget {
  const ProfileAiUsageCard({
    super.key,
    required this.usage,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
    required this.surfaceContainer,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
  });

  final AiUsage? usage;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;
  final Color surfaceContainer;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;

  String _format(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : hasError
          ? Column(
              children: [
                Text(
                  'Uso de IA indisponível no momento.',
                  style: GoogleFonts.inter(color: onSurfaceMuted),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Tentar novamente'),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tokens utilizados',
                  style: GoogleFonts.manrope(
                    color: onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _format(usage!.totalTokens),
                  style: GoogleFonts.manrope(
                    color: primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (usage!.inputTokens != null || usage!.outputTokens != null)
                  Row(
                    children: [
                      if (usage!.inputTokens != null)
                        Expanded(
                          child: _Detail(
                            label: 'Entrada',
                            value: _format(usage!.inputTokens!),
                            color: onSurfaceMuted,
                          ),
                        ),
                      if (usage!.outputTokens != null)
                        Expanded(
                          child: _Detail(
                            label: 'Saída',
                            value: _format(usage!.outputTokens!),
                            color: onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 12),
                Text(
                  'Total acumulado desde o início do registro. Não representa saldo nem limite disponível.',
                  style: GoogleFonts.inter(
                    color: onSurfaceMuted,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
                if (usage!.unreportedRequests > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Existem ${usage!.unreportedRequests} requisições ainda não contabilizadas; o total pode estar incompleto.',
                    style: GoogleFonts.inter(
                      color: const Color(0xFFFFC66D),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: GoogleFonts.inter(color: color, fontSize: 12),
    );
  }
}
