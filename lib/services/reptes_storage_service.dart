import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/repte_lector.dart';
import 'odoo_sync_service.dart';

class ReptesStorageService {
  static const _key = 'joc_lector_reptes';

  static Future<List<RepteLector>> carregarReptes() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final reptes = <RepteLector>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          reptes.add(RepteLector.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return reptes;
  }

  static Future<void> guardarReptes(List<RepteLector> reptes) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = jsonEncode(reptes.map((repte) => repte.toJson()).toList());
    await prefs.setString(_key, rawData);

    final sync = OdooSyncService();

    await sync.silenciosament(() => sync.sincronitzarReptes(reptes));
  }

  static Future<List<RepteLector>> carregarReptesClasse(
    String codiClasse,
  ) async {
    final tots = await carregarReptes();
    return tots.where((r) => r.codiClasse == codiClasse).toList();
  }

  static Future<void> afegirRepte(RepteLector repte) async {
    final reptes = await carregarReptes();
    reptes.add(repte);
    await guardarReptes(reptes);
  }

  static Future<void> eliminarRepte(String id) async {
    final reptes = await carregarReptes();
    reptes.removeWhere((r) => r.id == id);
    await guardarReptes(reptes);
  }

  static Future<void> actualitzarRepte(RepteLector repte) async {
    final reptes = await carregarReptes();
    final index = reptes.indexWhere((r) => r.id == repte.id);
    if (index != -1) {
      reptes[index] = repte;
      await guardarReptes(reptes);
    }
  }
}
