import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class Api {
  /// The whole prediction card. One call, cached for the session.
  static Future<List<Match>> matches() async {
    final body = await _get(Config.matches());
    final rows = (body['matches'] as List?) ?? const [];
    return rows
        .map((e) => Match.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<SlipDay> slips(String day) async {
    final body = await _get(Config.slips(day));
    return SlipDay.fromJson(body);
  }

  static Future<Map<String, dynamic>> _get(Uri uri) async {
    http.Response response;
    try {
      response = await http.get(uri).timeout(Config.timeout);
    } on TimeoutException {
      throw ApiException('The site took too long to answer. Try again.');
    } catch (_) {
      throw ApiException('No connection. Check your internet.');
    }

    if (response.statusCode != 200) {
      throw ApiException('The site answered ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw ApiException('Unexpected answer from the site.');

    // Frappe wraps successful answers in "message" and failures in "exc".
    if (decoded['message'] == null) {
      throw ApiException('The site sent no data for this day.');
    }
    final message = decoded['message'];
    if (message is! Map) throw ApiException('Unexpected answer from the site.');
    return Map<String, dynamic>.from(message);
  }
}
