import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/centre_admin_session.dart';

class CentreAdminAuthStorageService {
  static const _storage = FlutterSecureStorage();
  static const _key = 'joc_lector_centre_admin_session';

  static Future<void> guardarSessio(CentreAdminSession session) async {
    final value = jsonEncode(session.toJson());
    if (!kIsWeb) {
      try {
        await _storage.write(key: _key, value: value);
        return;
      } on MissingPluginException {
        // Fallback compatible amb proves i plataformes sense plugin.
      }
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, value);
  }

  static Future<CentreAdminSession?> carregarSessio() async {
    String? rawData;
    if (!kIsWeb) {
      try {
        rawData = await _storage.read(key: _key);
      } on MissingPluginException {
        // Fallback compatible amb proves i plataformes sense plugin.
      }
    }
    if (rawData == null) {
      final preferences = await SharedPreferences.getInstance();
      rawData = preferences.getString(_key);
    }

    if (rawData == null || rawData.trim().isEmpty) {
      return null;
    }

    final decoded = jsonDecode(rawData);

    if (decoded is! Map) {
      return null;
    }

    final session = CentreAdminSession.fromJson(
      Map<String, dynamic>.from(decoded),
    );

    return session.esValida ? session : null;
  }

  static Future<String> carregarToken() async {
    final session = await carregarSessio();
    return session?.token ?? '';
  }

  static Future<void> tancarSessio() async {
    if (!kIsWeb) {
      try {
        await _storage.delete(key: _key);
      } on MissingPluginException {
        // Fallback compatible amb proves i plataformes sense plugin.
      }
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
