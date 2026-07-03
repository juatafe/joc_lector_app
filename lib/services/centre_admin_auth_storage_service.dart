import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/centre_admin_session.dart';

class CentreAdminAuthStorageService {
  static const _key = 'joc_lector_centre_admin_session';

  static Future<void> guardarSessio(CentreAdminSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(session.toJson()));
  }

  static Future<CentreAdminSession?> carregarSessio() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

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
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
