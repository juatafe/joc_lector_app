import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/centre_lector.dart';
import '../models/docent_centre.dart';
import 'odoo_sync_service.dart';

class CentreStorageService {
  static const _centreKey = 'joc_lector_centre_actual';
  static const _docentsKey = 'joc_lector_docents_centre';

  static Future<CentreLector?> carregarCentre() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_centreKey);

    if (rawData == null) {
      return null;
    }

    final decoded = jsonDecode(rawData);

    if (decoded is! Map) {
      return null;
    }

    return CentreLector.fromJson(Map<String, dynamic>.from(decoded));
  }

  static Future<void> guardarCentre(CentreLector centre) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_centreKey, jsonEncode(centre.toJson()));

    final sync = OdooSyncService();

    await sync.silenciosament(() => sync.sincronitzarCentre(centre));
  }

  static Future<void> eliminarCentre() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_centreKey);
  }

  static Future<List<DocentCentre>> carregarDocents() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_docentsKey);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final docents = <DocentCentre>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          docents.add(DocentCentre.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return docents;
  }

  static Future<void> guardarDocents(List<DocentCentre> docents) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = jsonEncode(
      docents.map((docent) => docent.toJson()).toList(),
    );

    await prefs.setString(_docentsKey, rawData);
  }

  static Future<void> afegirDocent(DocentCentre docent) async {
    final docents = await carregarDocents();

    docents.add(docent);

    await guardarDocents(docents);
  }

  static Future<void> actualitzarDocent(DocentCentre docent) async {
    final docents = await carregarDocents();
    final index = docents.indexWhere((item) => item.id == docent.id);

    if (index == -1) {
      docents.add(docent);
    } else {
      docents[index] = docent;
    }

    await guardarDocents(docents);
  }

  static Future<void> eliminarDocent(String id) async {
    final docents = await carregarDocents();

    docents.removeWhere((docent) => docent.id == id);

    await guardarDocents(docents);
  }
}
