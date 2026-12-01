import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/nota_model.dart';

class ClimaService {
  final http.Client _client;
  final Duration timeout;

  ClimaService({http.Client? client, this.timeout = const Duration(seconds: 6)})
    : _client = client ?? http.Client();

  Future<ClimaResumo> buscarClima({
    required String cidade,
    double latitude = -21.245,
    double longitude = -45.000,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true',
    );

    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw Exception('Previsão indisponível (HTTP ${response.statusCode})');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('JSON inesperado');
      }
      return ClimaResumo.fromJson(decoded, cidade);
    } on TimeoutException {
      throw Exception('Tempo limite esgotado ao consultar o clima');
    } on FormatException {
      throw Exception('Dados do serviço de clima inválidos');
    } catch (_) {
      throw Exception('Falha ao consultar o serviço Web');
    }
  }
}
