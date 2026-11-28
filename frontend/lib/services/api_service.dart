import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String baseUrl = 'https://rota-verde-9gk6.onrender.com';

  static const FlutterSecureStorage storage = FlutterSecureStorage();

  // Cadastro
  static Future<Map<String, dynamic>> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final cronometro = Stopwatch()..start();

    late http.Response response;

    try {
      response = await http.post(
        Uri.parse('$baseUrl/api/usuarios/cadastro/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nome': nome,
          'email': email,
          'senha': senha,
        }),
      );
    } finally {
      cronometro.stop();
      debugPrint(
        'TEMPO DA REQUISIÇÃO DE CADASTRO: ${cronometro.elapsedMilliseconds} ms',
      );
    }

    return _tratarResposta(response);
  }

  // Login
static Future<Map<String, dynamic>> login({
  required String email,
  required String senha,
}) async {
  final cronometro = Stopwatch()..start();

  late http.Response response;

  try {
    response = await http.post(
      Uri.parse('$baseUrl/api/usuarios/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'senha': senha}),
    );
  } finally {
    cronometro.stop();
    debugPrint(
      'TEMPO DA REQUISIÇÃO DE LOGIN: ${cronometro.elapsedMilliseconds} ms',
    );
  }

  final dados = _tratarResposta(response);

  if (dados['access'] != null) {
    await storage.write(key: 'access_token', value: dados['access']);
  }

  if (dados['refresh'] != null) {
    await storage.write(key: 'refresh_token', value: dados['refresh']);
  }

  return dados;
}

    // Renovar o token de acesso usando o refresh token
  static Future<bool> _renovarAccessToken() async {
    final refreshToken = await storage.read(key: 'refresh_token');

    if (refreshToken == null) {
      return false;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/usuarios/token/refresh/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refreshToken}),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final dados = jsonDecode(response.body);
      final novoAccess = dados['access'];

      if (novoAccess != null) {
        await storage.write(
          key: 'access_token',
          value: novoAccess,
        );
        return true;
      }
    }

    return false;
  }

  // Repetir automaticamente uma requisição quando o token expirar
  static Future<http.Response> _requisicaoAutenticada(
    Future<http.Response> Function(String token) requisicao,
  ) async {
    final token = await storage.read(key: 'access_token');

    if (token == null) {
      throw Exception('Usuário não autenticado.');
    }

    var response = await requisicao(token);

    if (response.statusCode == 401) {
      final renovado = await _renovarAccessToken();

      if (!renovado) {
        throw Exception('Sessão expirada. Faça login novamente.');
      }

      final novoToken = await storage.read(key: 'access_token');

      if (novoToken == null) {
        throw Exception('Não foi possível renovar a sessão.');
      }

      response = await requisicao(novoToken);
    }

    return response;
  }

    // Consultar usuário autenticado
  static Future<Map<String, dynamic>> buscarPerfil() async {
    final response = await _requisicaoAutenticada(
      (token) => http.get(
        Uri.parse('$baseUrl/api/usuarios/me/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return _tratarResposta(response);
  }

    // Enviar relato de ocorrência
  static Future<Map<String, dynamic>> enviarRelato({
    required String categoria,
    required String descricao,
    required double latitude,
    required double longitude,
  }) async {
    final response = await _requisicaoAutenticada(
      (token) => http.post(
        Uri.parse('$baseUrl/api/relatos/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'categoria': categoria,
          'descricao': descricao,
          'latitude': latitude,
          'longitude': longitude,
        }),
      ),
    );

    return _tratarResposta(response);
  }

    // Listar relatos de ocorrência
  static Future<List<Map<String, dynamic>>> listarRelatos() async {
    final response = await _requisicaoAutenticada(
      (token) => http.get(
        Uri.parse('$baseUrl/api/relatos/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    final dados = response.body.isNotEmpty ? jsonDecode(response.body) : [];

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (dados is List) {
        return dados.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      if (dados is Map && dados['results'] is List) {
        return (dados['results'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      throw Exception('Formato de resposta inesperado.');
    }

    throw Exception(
      dados is Map ? dados.values.join('\n') : 'Erro ao buscar ocorrências.',
    );
  }

    // Excluir relato do usuário autenticado
  static Future<void> excluirRelato(int id) async {
    final response = await _requisicaoAutenticada(
      (token) => http.delete(
        Uri.parse('$baseUrl/api/relatos/$id/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode != 204 &&
        (response.statusCode < 200 || response.statusCode >= 300)) {
      throw Exception('Não foi possível excluir o relato.');
    }
  }

  // Listar relatos de todos os usuários para exibição no mapa
static Future<List<Map<String, dynamic>>> listarRelatosMapa() async {
  final response = await _requisicaoAutenticada(
    (token) => http.get(
      Uri.parse('$baseUrl/api/relatos/mapa/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ),
  );

  final dados = response.body.isNotEmpty ? jsonDecode(response.body) : [];

  if (response.statusCode >= 200 && response.statusCode < 300) {
    if (dados is List) {
      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    if (dados is Map && dados['results'] is List) {
      return (dados['results'] as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception('Formato de resposta inesperado.');
  }

  throw Exception('Não foi possível carregar as ocorrências do mapa.');
}

  // Buscar coordenadas de um destino pelo Google Places
  static Future<Map<String, double>> buscarCoordenadasDestino(
    String destino,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/rotas/buscar-destino/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'destino': destino}),
    );

    final dados = _tratarResposta(response);

    return {
      'latitude': (dados['latitude'] as num).toDouble(),
      'longitude': (dados['longitude'] as num).toDouble(),
    };
  }

    // Buscar sugestões de destinos pelo Google Places
  static Future<List<Map<String, dynamic>>> buscarSugestoesDestino(
    String consulta,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/rotas/sugestoes-destino/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'consulta': consulta}),
    );

    final dados = _tratarResposta(response);

    final sugestoes = dados['sugestoes'] as List;

    return sugestoes
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Encerrar sessão
  static Future<void> logout() async {
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'refresh_token');
  }

  // Tratar respostas do servidor
  static Map<String, dynamic> _tratarResposta(http.Response response) {
    final dados = response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(dados);
    }

    throw Exception(
      dados is Map
          ? dados.values.join('\n')
          : 'Erro na comunicação com o servidor.',
    );
  }

    // Calcular rota pelo backend
  static Future<Map<String, dynamic>> calcularRota({
    required double origemLatitude,
    required double origemLongitude,
    required double destinoLatitude,
    required double destinoLongitude,
    required String perfil,
  }) async {
    final response = await _requisicaoAutenticada(
      (token) => http.post(
        Uri.parse('$baseUrl/api/rotas/calcular/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'origem_latitude': origemLatitude,
          'origem_longitude': origemLongitude,
          'destino_latitude': destinoLatitude,
          'destino_longitude': destinoLongitude,
          'perfil': perfil,
        }),
      ),
    );

    print('STATUS DA ROTA: ${response.statusCode}');
    print('RESPOSTA DA ROTA: ${response.body}');

    return _tratarResposta(response);
  }
}
