import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TrainingContextCard extends StatelessWidget {
  const TrainingContextCard({
    super.key,
    required this.surfaceContainer,
    required this.onSurfaceMuted,
    this.text,
  });

  final Color surfaceContainer;
  final Color onSurfaceMuted;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final content = text?.trim();
    if (content == null || content.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O CONTEXTO',
            style: GoogleFonts.plusJakartaSans(
              color: onSurfaceMuted,
              fontSize: 10.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: GoogleFonts.inter(
              color: onSurfaceMuted,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
