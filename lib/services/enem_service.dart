import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/enem_question.dart';

class EnemService {
  static const _baseUrl = 'https://api.enem.dev';
  static const _year = 2023;

  static Future<List<EnemQuestion>> fetchQuestions({int limit = 10}) async {
    final uri = Uri.parse('$_baseUrl/v1/exams/$_year/questions');

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar questões (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rawQuestions = data['questions'] as List? ?? [];

    final questions = rawQuestions
        .map((e) => EnemQuestion.fromJson(e as Map<String, dynamic>))
        .where((q) => q.alternatives.isNotEmpty)
        .toList();

    if (questions.isEmpty) {
      throw Exception('Nenhuma questão encontrada para o ano $_year.');
    }

    return questions.take(limit).toList();
  }
}
