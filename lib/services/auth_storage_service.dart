import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/docent_session.dart';
import 'classes_storage_service.dart';

class AuthStorageService {
  static const _storage = FlutterSecureStorage();
  static const _sessionKey = 'joc_lector_docent_session';

  static Future<void> guardarSessio(DocentSession session) async {
    final rawData = jsonEncode(session.toJson());

    await _guardarRaw(rawData);
  }

  static Future<DocentSession?> carregarSessio() async {
    final rawData = await _carregarRaw();

    if (rawData == null || rawData.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(rawData);

    if (decoded is! Map) {
      return null;
    }

    final session = DocentSession.fromJson(Map<String, dynamic>.from(decoded));

    return session.esValida ? session : null;
  }

  static Future<String?> carregarToken() async {
    final session = await carregarSessio();

    return session?.accessToken;
  }

  static Future<void> eliminarSessio() async {
    await _eliminarRaw();
    await ClassesStorageService.eliminarCachesDocent();
  }

  static Future<bool> estaLogat() async {
    final session = await carregarSessio();

    return session != null;
  }

  static Future<void> esborrarSessio() {
    return eliminarSessio();
  }

  static Future<void> _guardarRaw(String rawData) async {
    if (!kIsWeb) {
      try {
        await _storage.write(key: _sessionKey, value: rawData);
        return;
      } on MissingPluginException {
        // En web/hot restart pot no estar registrat el plugin.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, rawData);
  }

  static Future<String?> _carregarRaw() async {
    if (!kIsWeb) {
      try {
        return await _storage.read(key: _sessionKey);
      } on MissingPluginException {
        // En web/hot restart pot no estar registrat el plugin.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  static Future<void> _eliminarRaw() async {
    if (!kIsWeb) {
      try {
        await _storage.delete(key: _sessionKey);
        return;
      } on MissingPluginException {
        // En web/hot restart pot no estar registrat el plugin.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
