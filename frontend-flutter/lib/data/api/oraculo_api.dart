import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class OraculoApi extends ChangeNotifier {
  OraculoApi._();

  static final instance = OraculoApi._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://oraculo.devopsenac.com',
  );

  String? _token;
  String? email;
  http.Client? clientForTests;
  int _session = 0;

  bool get autenticado => _token != null;

  Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Uri uri(String path) => Uri.parse('$baseUrl$path');

  dynamic decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401) {
        logout();
      }

      throw ApiException(response.statusCode, switch (response.statusCode) {
        401 => 'Credenciais invalidas ou sessao expirada.',
        403 => 'Voce nao possui permissao para esta operacao.',
        504 => 'A IA excedeu o tempo limite de resposta.',
        _ => 'Erro na API: HTTP ${response.statusCode}',
      });
    }

    if (response.bodyBytes.isEmpty) return null;

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<dynamic> get(String path) async {
    final session = _session;
    final client = clientForTests ?? http.Client();
    try {
      final response = await client
          .get(uri(path), headers: headers)
          .timeout(const Duration(seconds: 30));
      _checkSession(session);
      return decode(response);
    } finally {
      if (clientForTests == null) client.close();
    }
  }

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    int timeout = 30,
  }) async {
    final session = _session;
    final client = clientForTests ?? http.Client();
    try {
      final response = await client
          .post(uri(path), headers: headers, body: jsonEncode(body))
          .timeout(Duration(seconds: timeout));
      _checkSession(session);
      return decode(response);
    } finally {
      if (clientForTests == null) client.close();
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    logout();

    final result = Map<String, dynamic>.from(
      await post('/api/auth/login', {
        'email': email.trim(),
        'password': password,
      }),
    );

    final token = result['accessToken'];

    if (token is! String || token.isEmpty) {
      throw const ApiException(500, 'A API nao retornou um token valido.');
    }

    _token = token;
    this.email = email.trim();
    notifyListeners();

    return result;
  }

  Future<dynamic> usuarioAtual() => get('/api/users/me');

  Future<dynamic> departamentos() => get('/api/departments');

  Future<dynamic> fontes() => get('/api/sources');

  Future<Map<String, dynamic>> perguntar(String pergunta) async {
    return Map<String, dynamic>.from(
      await post('/api/chat/ask', {'question': pergunta.trim()}, timeout: 300),
    );
  }

  Future<dynamic> registrarConhecimento(Map<String, dynamic> dados) =>
      post('/api/knowledge', dados, timeout: 180);

  Future<dynamic> upload({
    required Uint8List bytes,
    required String filename,
    required String title,
    required String sourceDate,
    String sourceType = 'document',
    String visibility = 'internal',
    String? departmentId,
  }) async {
    final request = http.MultipartRequest('POST', uri('/api/sources/upload'));

    request.headers.addAll({
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });

    request.fields.addAll({
      'title': title,
      'source_type': sourceType,
      'source_date': sourceDate,
      'visibility': visibility,
      if (departmentId != null) 'department_id': departmentId,
    });

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: MediaType.parse(mediaType(filename)),
      ),
    );

    final session = _session;
    final client = clientForTests ?? http.Client();
    try {
      final response = await (() async {
        final streamed = await client.send(request);
        return http.Response.fromStream(streamed);
      })().timeout(const Duration(seconds: 180));
      _checkSession(session);
      return decode(response);
    } finally {
      if (clientForTests == null) client.close();
    }
  }

  static String mediaType(String filename) => switch (filename
      .split('.')
      .last
      .toLowerCase()) {
    'pdf' => 'application/pdf',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'txt' || 'md' => 'text/plain',
    _ => throw const ApiException(400, 'Formato não suportado.'),
  };

  static List<Map<String, dynamic>> sourceRows(dynamic data) {
    final rows = data is List
        ? data
        : data is Map
        ? (data['content'] ?? data['sources'])
        : null;
    if (rows is! List)
      throw const FormatException('Formato inesperado da lista de fontes');
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  void _checkSession(int session) {
    if (session != _session) throw const ApiException(401, 'Sessão encerrada.');
  }

  void logout() {
    _session++;
    _token = null;
    email = null;
    notifyListeners();
  }
}
