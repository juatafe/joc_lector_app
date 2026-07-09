import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/notificacio_lectora.dart';

class NotificacionsService {
  static const _key = 'joc_lector_notificacions';

  static Future<List<NotificacioLectora>> carregarNotificacions() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final notificacions = <NotificacioLectora>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          notificacions.add(
            NotificacioLectora.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    notificacions.sort((a, b) => b.dataCreacio.compareTo(a.dataCreacio));

    return notificacions;
  }

  static Future<void> guardarNotificacions(
    List<NotificacioLectora> notificacions,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = jsonEncode(
      notificacions.map((notificacio) => notificacio.toJson()).toList(),
    );

    await prefs.setString(_key, rawData);
  }

  static Future<void> afegirNotificacio(NotificacioLectora notificacio) async {
    final notificacions = await carregarNotificacions();

    notificacions.insert(0, notificacio);

    await guardarNotificacions(notificacions);
  }

  static Future<void> marcarComLlegida(String id) async {
    final notificacions = await carregarNotificacions();
    final index = notificacions.indexWhere(
      (notificacio) => notificacio.id == id,
    );

    if (index == -1) {
      return;
    }

    notificacions[index] = notificacions[index].copyWith(llegida: true);

    await guardarNotificacions(notificacions);
  }

  static NotificacioLectora crearReportIncidencia({
    required String llibreId,
    required String llibreTitol,
    required String reportador,
    required String descripcio,
    required String creatPerDesti,
  }) {
    final ara = DateTime.now().toIso8601String();
    return NotificacioLectora(
      id: 'report_${DateTime.now().microsecondsSinceEpoch}',
      tipus: NotificacioLectoraTipus.reportIncidencia,
      titol: 'Incidència en "$llibreTitol"',
      missatge: 'Report de $reportador: $descripcio',
      llibreId: llibreId,
      dataCreacio: ara,
      llegida: false,
    );
  }

  static Future<void> marcarTotesComLlegides() async {
    final notificacions = await carregarNotificacions();
    final actualitzades = notificacions
        .map((notificacio) => notificacio.copyWith(llegida: true))
        .toList();

    await guardarNotificacions(actualitzades);
  }

  static Future<int> comptarNoLlegides() async {
    final notificacions = await carregarNotificacions();

    return notificacions.where((notificacio) => !notificacio.llegida).length;
  }
}
