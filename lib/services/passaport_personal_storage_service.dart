import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/llibre.dart';

class PassaportPersonalStorageService {
  static const _key = 'joc_lector_passaport_personal';

  static Future<List<Llibre>> carregarLlibres() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final llibres = <Llibre>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          llibres.add(Llibre.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return llibres;
  }

  static Future<void> guardarLlibres(List<Llibre> llibres) async {
    final prefs = await SharedPreferences.getInstance();

    final rawData = jsonEncode(
      llibres.map((llibre) => llibre.toJson()).toList(),
    );

    await prefs.setString(_key, rawData);
  }

  static List<Llibre> fusionar({
    required List<Llibre> base,
    required List<Llibre> entrants,
  }) {
    final resultat = List<Llibre>.from(base);

    for (final entrant in entrants) {
      final index = resultat.indexWhere(
        (llibre) => _idLlibre(llibre) == _idLlibre(entrant),
      );

      if (index == -1) {
        resultat.add(entrant);
        continue;
      }

      resultat[index] = _millorVersio(resultat[index], entrant);
    }

    return resultat;
  }

  static String _idLlibre(Llibre llibre) {
    if (llibre.llibreId.trim().isNotEmpty) {
      return 'id:${llibre.llibreId.trim()}';
    }

    if (llibre.isbn.trim().isNotEmpty) {
      return 'isbn:${_normalitza(llibre.isbn)}';
    }

    return '${_normalitza(llibre.titol)}|${_normalitza(llibre.autor)}';
  }

  static String _normalitza(String text) {
    return text.trim().toLowerCase();
  }

  static Llibre _millorVersio(Llibre actual, Llibre entrant) {
    final dataActual = DateTime.tryParse(actual.dataActualitzacio);
    final dataEntrant = DateTime.tryParse(entrant.dataActualitzacio);

    if (dataActual == null && dataEntrant != null) {
      return entrant;
    }

    if (dataActual != null && dataEntrant != null) {
      if (dataEntrant.isAfter(dataActual)) {
        return entrant;
      }
    }

    if (!actual.teEvidenciaCompleta && entrant.teEvidenciaCompleta) {
      return entrant;
    }

    if (actual.validacio != LlibreValidacio.validat &&
        entrant.validacio == LlibreValidacio.validat) {
      return entrant;
    }

    if (!actual.visiblePublicament && entrant.visiblePublicament) {
      return entrant;
    }

    return actual;
  }
}
