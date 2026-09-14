import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/ai_usage.dart';

class AiUsageService {
  static const _baseUrl = String.fromEnvironment('API_BASE_URL');

  static Future<AiUsage> fetchForCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const AiUsageException('Sessão não autenticada.');
    }
    if (_baseUrl.isEmpty) {
      throw const AiUsageException('API não configurada.');
    }

    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const AiUsageException('Não foi possível autenticar a consulta.');
    }

    final base = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final response = await http
        .get(
          Uri.parse('$base/ai/usage'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw AiUsageException(
        'Não foi possível consultar o uso (${response.statusCode}).',
      );
    }

    try {
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const FormatException();
      }
      return AiUsage.fromJson(body);
    } on FormatException {
      throw const AiUsageException('Resposta inválida da API.');
    }
  }
}

class AiUsageException implements Exception {
  const AiUsageException(this.message);

  final String message;

  @override
  String toString() => message;
}
