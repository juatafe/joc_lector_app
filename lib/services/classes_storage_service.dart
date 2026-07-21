import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/classe_lectora.dart';
import 'odoo_sync_service.dart';

class ClassesStorageService {
  static const _key = 'joc_lector_classes_professor';

  static String _teacherKey(String identity) =>
      '${_key}_v2_${base64Url.encode(utf8.encode(identity))}';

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

  static Future<List<ClasseLectora>> carregarClassesDocentInstitucional(
    String identity,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_teacherKey(identity));
    if (rawData == null) return const [];
    final decoded = jsonDecode(rawData);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((item) => ClasseLectora.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<void> guardarCacheDocentInstitucional(
    String identity,
    List<ClasseLectora> classes,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(classes.map((item) => item.toJson()).toList());
    await prefs.setString(_teacherKey(identity), data);
    await prefs.setString(_key, data);
  }

  static Future<void> eliminarCachesDocent() async {
    final prefs = await SharedPreferences.getInstance();
    final teacherKeys = prefs
        .getKeys()
        .where((key) => key == _key || key.startsWith('${_key}_v2_'))
        .toList();
    for (final key in teacherKeys) {
      await prefs.remove(key);
    }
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
