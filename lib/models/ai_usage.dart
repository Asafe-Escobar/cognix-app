class AiUsage {
  const AiUsage({
    required this.totalTokens,
    required this.inputTokens,
    required this.outputTokens,
    required this.unreportedRequests,
  });

  final int totalTokens;
  final int? inputTokens;
  final int? outputTokens;
  final int unreportedRequests;

  factory AiUsage.fromJson(Map<String, dynamic> json) {
    int? readInt(String key) {
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    final totalTokens = readInt('total_tokens');
    if (totalTokens == null) throw const FormatException();

    return AiUsage(
      totalTokens: totalTokens,
      inputTokens: readInt('input_tokens'),
      outputTokens: readInt('output_tokens'),
      unreportedRequests: readInt('unreported_requests') ?? 0,
    );
  }
}
