import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models.dart';
import 'greenhouse_provider.dart';

const offline =
    'Impossible de joindre AquaBot. Vérifiez la connexion au serveur.';

class ChatService {
  final http.Client client;
  ChatService([http.Client? transport]) : client = transport ?? http.Client();
  Uri url(String path) {
    const configured = String.fromEnvironment('API_BASE_URL');
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    final uri = Uri.parse(
      '${configured.isEmpty ? "http://$host:8000" : configured}$path',
    );
    if (kReleaseMode && uri.scheme != 'https') {
      throw 'Adresse HTTPS requise en production.';
    }
    return uri;
  }

  Future<String> health() async {
    try {
      final response = await client
          .get(url('/health'))
          .timeout(const Duration(seconds: 4));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['status'] == 'ok') {
        return data['configured'] == true
            ? 'Serveur connecté'
            : 'Serveur connecté · Clé absente';
      }
    } catch (e) {
      if (e is String) {
        return e;
      }
    }
    return 'Serveur hors ligne';
  }

  Future<String> send(
    String message,
    GreenhouseProvider g,
    List<ChatMessage> history,
  ) async {
    final body = {
      'message': message,
      'context': g.getGreenhouseContext(),
      'history': history.reversed
          .take(8)
          .toList()
          .reversed
          .map((m) => m.json())
          .toList(),
    };
    try {
      final response = await client
          .post(
            url('/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200 && data['success'] == true) {
        return data['reply'] as String;
      }
      if (data['detail'] is String) {
        throw data['detail'] as String;
      }
    } catch (e) {
      if (e is String) {
        rethrow;
      }
    }
    throw offline;
  }
}
