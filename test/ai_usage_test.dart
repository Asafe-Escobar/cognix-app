import 'package:cognix/models/ai_usage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converte o contrato completo de uso de IA', () {
    final usage = AiUsage.fromJson({
      'total_tokens': 1200,
      'input_tokens': 800,
      'output_tokens': 400,
      'unreported_requests': 2,
    });

    expect(usage.totalTokens, 1200);
    expect(usage.inputTokens, 800);
    expect(usage.outputTokens, 400);
    expect(usage.unreportedRequests, 2);
  });

  test('aceita detalhes opcionais', () {
    final usage = AiUsage.fromJson({'total_tokens': 1200});

    expect(usage.inputTokens, isNull);
    expect(usage.outputTokens, isNull);
    expect(usage.unreportedRequests, 0);
  });

  test('não transforma total ausente em zero', () {
    expect(() => AiUsage.fromJson({}), throwsFormatException);
  });
}
