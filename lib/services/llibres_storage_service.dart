import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import 'classes_storage_service.dart';
import 'odoo_sync_service.dart';
import 'passaport_personal_storage_service.dart';

class LlibresStorageService {
  static String _key(String codiClasse) {
    return 'joc_lector_llibres_${codiClasse.trim().toUpperCase()}';
  }

  static Future<List<Llibre>> carregarLlibres(String codiClasse) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key(codiClasse));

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

  static Future<void> eliminarLlibres(String codiClasse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(codiClasse));
  }

  static Future<void> guardarLlibres({
    required String codiClasse,
    required List<Llibre> llibres,
    bool sincronitzar = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalitzats = _normalitzarLectures(llibres);

    final rawData = jsonEncode(
      normalitzats.map((llibre) => llibre.toJson()).toList(),
    );

    await prefs.setString(_key(codiClasse), rawData);

    if (!sincronitzar) {
      return;
    }

    final lecturesAmbContext = normalitzats.where((llibre) {
      return llibre.codiAcces.trim().isNotEmpty;
    }).toList();

    if (lecturesAmbContext.isEmpty) {
      return;
    }

    final primeraLectura = lecturesAmbContext.first;
    final sync = OdooSyncService();

    await sync.silenciosament(() async {
      final sincronitzades = await sync.sincronitzarLecturesAlumne(
        codiAcces: primeraLectura.codiAcces,
        codiClasse: primeraLectura.codiClasse.isNotEmpty
            ? primeraLectura.codiClasse
            : codiClasse,
        alumneId: primeraLectura.alumneId,
        lectures: lecturesAmbContext,
      );

      if (sincronitzades.isNotEmpty) {
        await guardarLlibres(
          codiClasse: codiClasse,
          llibres: sincronitzades,
          sincronitzar: false,
        );
      }
    });
  }

  static Future<List<Llibre>> sincronitzarLectures({
    required String codiClasse,
    required List<Llibre> llibres,
  }) async {
    final normalitzats = _normalitzarLectures(llibres);
    final lecturesAmbContext = normalitzats
        .where((llibre) => llibre.codiAcces.trim().isNotEmpty)
        .toList();

    if (lecturesAmbContext.isEmpty) {
      return normalitzats;
    }

    final primeraLectura = lecturesAmbContext.first;
    final sync = OdooSyncService();

    try {
      final sincronitzades = await sync.sincronitzarLecturesAlumne(
        codiAcces: primeraLectura.codiAcces,
        codiClasse: primeraLectura.codiClasse.isNotEmpty
            ? primeraLectura.codiClasse
            : codiClasse,
        alumneId: primeraLectura.alumneId,
        lectures: lecturesAmbContext,
      );

      await guardarLlibres(
        codiClasse: codiClasse,
        llibres: sincronitzades,
        sincronitzar: false,
      );

      return sincronitzades;
    } catch (error) {
      final ara = DateTime.now().toIso8601String();
      final ambError = normalitzats
          .map(
            (llibre) => llibre.copyWith(
              syncStatus: LlibreSyncStatus.error,
              lastSyncAt: ara,
              syncError: error.toString(),
            ),
          )
          .toList();

      await guardarLlibres(
        codiClasse: codiClasse,
        llibres: ambError,
        sincronitzar: false,
      );

      return ambError;
    }
  }

  static List<Llibre> _normalitzarLectures(List<Llibre> llibres) {
    return llibres.map((llibre) {
      final clientUid = llibre.clientUid.isNotEmpty
          ? llibre.clientUid
          : _generarClientUid(llibre);

      return llibre.copyWith(clientUid: clientUid);
    }).toList();
  }

  static String _generarClientUid(Llibre llibre) {
    final base = [
      llibre.codiAcces,
      llibre.codiClasse,
      llibre.llibreId,
      llibre.isbn,
      llibre.titol,
      llibre.autor,
      llibre.dataAfegit,
      DateTime.now().microsecondsSinceEpoch,
    ].join('|');

    return base.hashCode.abs().toString();
  }

  static Future<int> substituirLlibreEnLectures({
    required LlibreCataleg origen,
    required LlibreCataleg desti,
  }) async {
    final classes = await ClassesStorageService.carregarClasses();
    final codis = <String>{};

    for (final classe in classes) {
      codis.add(classe.codi);

      for (final alumne in classe.alumnes) {
        codis.add(alumne.codiAcces);
      }
    }

    var lecturesActualitzades = 0;

    for (final codi in codis) {
      final codiNet = codi.trim();

      if (codiNet.isEmpty) {
        continue;
      }

      final llibres = await carregarLlibres(codiNet);
      var canviat = false;

      final actualitzats = llibres.map((llibre) {
        final nouLlibre = _substituirSiCal(
          llibre: llibre,
          origen: origen,
          desti: desti,
        );

        if (!identical(nouLlibre, llibre)) {
          lecturesActualitzades++;
          canviat = true;
        }

        return nouLlibre;
      }).toList();

      if (canviat) {
        await guardarLlibres(codiClasse: codiNet, llibres: actualitzats);
      }
    }

    final personals = await PassaportPersonalStorageService.carregarLlibres();
    var personalsCanviats = false;

    final personalsActualitzats = personals.map((llibre) {
      final nouLlibre = _substituirSiCal(
        llibre: llibre,
        origen: origen,
        desti: desti,
      );

      if (!identical(nouLlibre, llibre)) {
        lecturesActualitzades++;
        personalsCanviats = true;
      }

      return nouLlibre;
    }).toList();

    if (personalsCanviats) {
      await PassaportPersonalStorageService.guardarLlibres(
        personalsActualitzats,
      );
    }

    return lecturesActualitzades;
  }

  static Llibre _substituirSiCal({
    required Llibre llibre,
    required LlibreCataleg origen,
    required LlibreCataleg desti,
  }) {
    if (!_corresponAOrigen(llibre: llibre, origen: origen)) {
      return llibre;
    }

    return llibre.copyWith(
      llibreId: desti.id,
      titol: desti.titol,
      autor: desti.autor,
      pagines: desti.pagines,
      isbn: desti.isbn,
      editorial: desti.editorial,
      portadaUrl: desti.portadaUrl,
      portadaLocalPath: desti.portadaLocalPath,
      dataActualitzacio: DateTime.now().toIso8601String(),
    );
  }

  static bool _corresponAOrigen({
    required Llibre llibre,
    required LlibreCataleg origen,
  }) {
    if (llibre.llibreId.isNotEmpty) {
      return llibre.llibreId == origen.id;
    }

    final mateixIsbn =
        _normalitza(llibre.isbn).isNotEmpty &&
        _normalitza(llibre.isbn) == _normalitza(origen.isbn);

    if (mateixIsbn) {
      return true;
    }

    return _normalitza(llibre.titol) == _normalitza(origen.titol) &&
        _normalitza(llibre.autor) == _normalitza(origen.autor);
  }

  static String _normalitza(String text) {
    const accents = {
      'à': 'a',
      'á': 'a',
      'è': 'e',
      'é': 'e',
      'í': 'i',
      'ï': 'i',
      'ò': 'o',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ç': 'c',
      'À': 'a',
      'Á': 'a',
      'È': 'e',
      'É': 'e',
      'Í': 'i',
      'Ï': 'i',
      'Ò': 'o',
      'Ó': 'o',
      'Ú': 'u',
      'Ü': 'u',
      'Ç': 'c',
    };

    var resultat = text.trim().toLowerCase();

    accents.forEach((origen, desti) {
      resultat = resultat.replaceAll(origen, desti);
    });

    return resultat
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
