import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/classe_lectora.dart';
import 'odoo_sync_service.dart';

class ClassesStorageService {
  static const _key = 'joc_lector_classes_professor';
  static const _keyEliminades = 'joc_lector_classes_eliminades';

  static Future<List<String>> carregarClassesEliminades() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_keyEliminades);

    if (rawData == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawData);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {}

    return [];
  }

  static Future<void> marcarClasseEliminada(String codi) async {
    final eliminades = await carregarClassesEliminades();
    final codiNet = codi.trim().toUpperCase();

    if (!eliminades.contains(codiNet)) {
      eliminades.add(codiNet);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEliminades, jsonEncode(eliminades));
  }

  static Future<List<ClasseLectora>> carregarClasses() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final classes = <ClasseLectora>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          classes.add(ClasseLectora.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return classes;
  }

  static Future<void> guardarClasses(List<ClasseLectora> classes) async {
    final prefs = await SharedPreferences.getInstance();

    final rawData = jsonEncode(
      classes.map((classe) => classe.toJson()).toList(),
    );

    await prefs.setString(_key, rawData);

    final sync = OdooSyncService();

    await sync.silenciosament(() => sync.sincronitzarClasses(classes));
  }

  static Future<List<ClasseLectora>> carregarClassesCentre(
    String centreId,
  ) async {
    final centreNet = centreId.trim();

    if (centreNet.isEmpty) {
      return [];
    }

    final classes = await carregarClasses();

    return classes.where((classe) => classe.centreId == centreNet).toList();
  }

  static Future<List<ClasseLectora>> carregarClassesDocent(
    String docentId,
  ) async {
    final docentNet = docentId.trim();

    if (docentNet.isEmpty) {
      return [];
    }

    final classes = await carregarClasses();

    return classes.where((classe) => classe.docentId == docentNet).toList();
  }

  static Future<List<ClasseLectora>> carregarClassesDocentEmail(
    String email,
  ) async {
    final emailNet = email.trim().toLowerCase();

    if (emailNet.isEmpty) {
      return [];
    }

    final classes = await carregarClasses();

    return classes
        .where((classe) => classe.docentEmail.trim().toLowerCase() == emailNet)
        .toList();
  }

  static Future<void> actualitzarClasse(ClasseLectora classe) async {
    final classes = await carregarClasses();
    final index = classes.indexWhere((item) => item.codi == classe.codi);

    if (index == -1) {
      classes.add(classe);
    } else {
      classes[index] = classe;
    }

    await guardarClasses(classes);
  }

  static Future<({ClasseLectora classe, AlumneClasse alumne})?>
  buscarPerCodiAlumne(String codiAcces) async {
    final classes = await carregarClasses();
    final codiNet = codiAcces.trim().toUpperCase();

    for (final classe in classes) {
      for (final alumne in classe.alumnes) {
        if (alumne.codiAcces.toUpperCase() == codiNet) {
          return (classe: classe, alumne: alumne);
        }
      }
    }

    return null;
  }
}
