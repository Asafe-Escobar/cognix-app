class EnemAlternative {
  final String letter;
  final String text;

  const EnemAlternative({required this.letter, required this.text});

  factory EnemAlternative.fromJson(Map<String, dynamic> json) {
    return EnemAlternative(
      letter: (json['letter'] as String?)?.toUpperCase() ?? '',
      text: json['text'] as String? ?? '',
    );
  }
}

class EnemQuestion {
  final int index;
  final String discipline;
  final String? context;
  final String alternativesIntroduction;
  final List<EnemAlternative> alternatives;
  final List<String> files;
  final String? correctAlternative;

  const EnemQuestion({
    required this.index,
    required this.discipline,
    this.context,
    required this.alternativesIntroduction,
    required this.alternatives,
    required this.files,
    this.correctAlternative,
  });

  factory EnemQuestion.fromJson(Map<String, dynamic> json) {
    final rawAlts = json['alternatives'] as List? ?? [];
    final rawFiles = json['files'] as List? ?? [];

    return EnemQuestion(
      index: json['index'] as int? ?? 0,
      discipline: json['discipline'] as String? ?? 'ENEM',
      context: json['context'] as String?,
      alternativesIntroduction:
          json['alternativesIntroduction'] as String? ?? '',
      alternatives: rawAlts
          .map((e) => EnemAlternative.fromJson(e as Map<String, dynamic>))
          .toList(),
      files: rawFiles.whereType<String>().toList(),
      correctAlternative: json['correctAlternative'] as String?,
    );
  }
}
