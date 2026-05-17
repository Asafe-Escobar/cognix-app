import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TrainingPromptCard extends StatelessWidget {
  const TrainingPromptCard({
    super.key,
    required this.surfaceContainer,
    required this.onSurface,
    this.text,
  });

  final Color surfaceContainer;
  final Color onSurface;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final content = text?.trim() ?? '';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        content.isNotEmpty
            ? content
            : 'Leia o contexto acima e responda a questão.',
        style: GoogleFonts.manrope(
          color: onSurface,
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
