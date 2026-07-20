import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import 'classes_storage_service.dart';
import 'auth_storage_service.dart';
import 'llibres_storage_service.dart';
import 'odoo_api_service.dart';

class CatalegLlibresService {
  static const _key = 'joc_lector_cataleg_llibres';

  static Future<List<LlibreCataleg>> carregarCataleg() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final llibres = <LlibreCataleg>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          llibres.add(LlibreCataleg.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return llibres;
  }

  static Future<void> guardarCataleg(List<LlibreCataleg> llibres) async {
    final prefs = await SharedPreferences.getInstance();

    final rawData = jsonEncode(
      llibres.map((llibre) => llibre.toJson()).toList(),
    );

    await prefs.setString(_key, rawData);
  }

  static Future<List<LlibreCataleg>> sincronitzarCatalegOdoo({
    Future<List<LlibreCataleg>> Function()? carregarRemots,
  }) async {
    final remots = await (carregarRemots ?? OdooApiService().carregarCataleg)();

    // Odoo és la font de veritat: una resposta correcta, també si és buida,
    // substituïx la còpia local. Si la petició falla, l'excepció permet que la
    // pantalla conserve el fallback offline que ja tenia.
    await guardarCataleg(remots);

    return remots;
  }

  static List<LlibreCataleg> fusionarCataleg({
    required List<LlibreCataleg> base,
    required List<LlibreCataleg> entrants,
  }) {
    final resultat = List<LlibreCataleg>.from(base);

    for (final entrant in entrants) {
      final index = resultat.indexWhere(
        (local) => _mateixCataleg(local, entrant),
      );

      if (index == -1) {
        resultat.add(entrant);
      } else {
        resultat[index] = _millorFitxa(resultat[index], entrant);
      }
    }

    return resultat;
  }

  static Future<List<LlibreCataleg>> buscar(String text) async {
    final cataleg = await carregarCataleg();

    final query = normalitzarText(text);

    if (query.isEmpty) {
      return [];
    }

    final resultats = cataleg.where((llibre) {
      final etiquetes = llibre.etiquetes
          .map(normalitzarText)
          .where((item) => item.isNotEmpty)
          .join(' ');

      final corpus = [
        llibre.titol,
        llibre.subtitol,
        llibre.autor,
        llibre.editorial,
        llibre.isbn,
        llibre.idioma,
        etiquetes,
      ].map(normalitzarText).join(' ');

      return corpus.contains(query);
    }).toList();

    resultats.sort((a, b) {
      final scoreA = _scoreCerca(a, query);
      final scoreB = _scoreCerca(b, query);

      if (scoreA != scoreB) {
        return scoreA.compareTo(scoreB);
      }

      return a.titol.toLowerCase().compareTo(b.titol.toLowerCase());
    });

    return resultats;
  }

  static Future<List<LlibreCataleg>> buscarExtern(String text) async {
    final query = text.trim();
    if (query.isEmpty) {
      return [];
    }

    final api = OdooApiService();
    final isLikelyIsbn = RegExp(r'^[\d\-Xx]{10,17}$').hasMatch(query);

    final rawResults = isLikelyIsbn
        ? await api.buscarLlibresExterns(isbn: query, maxResults: 5)
        : await api.buscarLlibresExterns(query: query, maxResults: 5);

    if (rawResults.isEmpty) {
      return [];
    }

    return rawResults.map((raw) {
      final authors = raw['authors'];
      final autor = authors is List && authors.isNotEmpty
          ? authors.first.toString()
          : '';

      final pages = raw['pages'];
      final pagines = pages is int ? pages : 0;

      final year = raw['year'];
      final anyPub = year?.toString() ?? '';

      final subjects = raw['subjects'];
      final etiquetes = subjects is List
          ? subjects.map((s) => s.toString()).toList()
          : <String>[];

      return LlibreCataleg(
        id: 'ext_${raw['source_id'] ?? raw['isbn13'] ?? DateTime.now().microsecondsSinceEpoch}',
        titol: raw['title']?.toString() ?? '',
        autor: autor,
        pagines: pagines,
        editorial: raw['publisher']?.toString() ?? '',
        isbn:
            raw['isbn13']?.toString() ??
            (raw['isbn'] is List && (raw['isbn'] as List).isNotEmpty
                ? raw['isbn'].first.toString()
                : ''),
        anyPublicacio: anyPub,
        idioma: raw['language']?.toString() ?? '',
        etiquetes: etiquetes,
        sinopsi: raw['description']?.toString() ?? '',
        portadaUrl: raw['cover_url']?.toString() ?? '',
        pendentRevisio: false,
        creatPer: 'extern',
        dataCreacio: DateTime.now().toIso8601String(),
        dataActualitzacio: DateTime.now().toIso8601String(),
        actiu: true,
      );
    }).toList();
  }

  static Future<LlibreCataleg?> buscarPerIsbn(String isbn) async {
    final isbnNet = normalitzarText(isbn);

    if (isbnNet.isEmpty) {
      return null;
    }

    final cataleg = await carregarCataleg();

    for (final llibre in cataleg) {
      if (normalitzarText(llibre.isbn) == isbnNet) {
        return llibre;
      }
    }

    return null;
  }

  static bool _mateixCataleg(LlibreCataleg a, LlibreCataleg b) {
    if (a.id.isNotEmpty && a.id == b.id) {
      return true;
    }

    if (a.isbn.isNotEmpty &&
        b.isbn.isNotEmpty &&
        normalitzarText(a.isbn) == normalitzarText(b.isbn)) {
      return true;
    }

    return _mateixLlibre(
      titolA: a.titol,
      autorA: a.autor,
      titolB: b.titol,
      autorB: b.autor,
    );
  }

  static LlibreCataleg _millorFitxa(
    LlibreCataleg actual,
    LlibreCataleg entrant,
  ) {
    final dataActual = DateTime.tryParse(actual.dataActualitzacio);
    final dataEntrant = DateTime.tryParse(entrant.dataActualitzacio);

    if (dataActual == null && dataEntrant != null) {
      return entrant;
    }

    if (dataActual != null &&
        dataEntrant != null &&
        dataEntrant.isAfter(dataActual)) {
      return entrant;
    }

    if (actual.pendentRevisio && !entrant.pendentRevisio) {
      return entrant;
    }

    return actual;
  }

  static String normalitzarText(String text) {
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

  static Future<LlibreCataleg> obtenirOCrearDesDeLectura(Llibre llibre) async {
    final cataleg = await carregarCataleg();
    final ara = DateTime.now().toIso8601String();

    if (llibre.llibreId.isNotEmpty) {
      final existent = cataleg.where((item) => item.id == llibre.llibreId);

      if (existent.isNotEmpty) {
        return existent.first;
      }
    }

    final isbnNet = normalitzarText(llibre.isbn);

    if (isbnNet.isNotEmpty) {
      final existentPerIsbn = cataleg.where(
        (item) => normalitzarText(item.isbn) == isbnNet,
      );

      if (existentPerIsbn.isNotEmpty) {
        return existentPerIsbn.first;
      }
    }

    final index = cataleg.indexWhere(
      (item) => _mateixLlibre(
        titolA: item.titol,
        autorA: item.autor,
        titolB: llibre.titol,
        autorB: llibre.autor,
      ),
    );

    if (index != -1) {
      return cataleg[index];
    }

    final nou = LlibreCataleg(
      id: _generarId(),
      titol: llibre.titol,
      autor: llibre.autor,
      pagines: llibre.pagines,
      editorial: llibre.editorial,
      isbn: llibre.isbn,
      portadaUrl: llibre.portadaUrl,
      portadaLocalPath: llibre.portadaLocalPath,
      pendentRevisio: true,
      creatPer: 'alumne',
      dataCreacio: ara,
      dataActualitzacio: ara,
      actiu: true,
    );

    cataleg.add(nou);
    await guardarCataleg(cataleg);

    return nou;
  }

  static Future<void> actualitzarLlibre(LlibreCataleg llibreActualitzat) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    final LlibreCataleg llibreServidor;
    if (token.trim().isNotEmpty) {
      llibreServidor = await OdooApiService().guardarLlibreCataleg(
        llibreActualitzat,
      );
    } else {
      llibreServidor = llibreActualitzat;
    }

    final cataleg = await carregarCataleg();

    final index = cataleg.indexWhere(
      (item) =>
          item.id == llibreActualitzat.id ||
          item.id == llibreServidor.id ||
          _mateixCataleg(item, llibreServidor),
    );

    final ara = DateTime.now().toIso8601String();
    final llibreNet = llibreServidor.copyWith(dataActualitzacio: ara);

    if (index == -1) {
      cataleg.add(
        llibreNet.copyWith(
          dataCreacio: llibreNet.dataCreacio.isEmpty
              ? ara
              : llibreNet.dataCreacio,
        ),
      );
    } else {
      cataleg[index] = llibreNet;
    }

    await guardarCataleg(cataleg);
  }

  static Future<void> afegirLlibre(LlibreCataleg llibre) async {
    await actualitzarLlibre(llibre);
  }

  static Future<bool> eliminarLlibre(String id) async {
    await OdooApiService().eliminarLlibreCataleg(id);

    final cataleg = await carregarCataleg();
    final index = cataleg.indexWhere((item) => item.id == id);

    if (index != -1) {
      cataleg.removeAt(index);
      await guardarCataleg(cataleg);
    }

    return true;
  }

  static Future<void> proposarEliminarLlibre({
    required String id,
    required String motiu,
  }) {
    return OdooApiService().proposarEliminarLlibreCataleg(
      llibreId: id,
      motiu: motiu,
    );
  }

  static Future<void> actualitzarFitxaLlibre(LlibreCataleg llibreActualitzat) {
    return actualitzarLlibre(llibreActualitzat);
  }

  static Future<LlibreCataleg?> fusionarLlibres({
    required String llibreOrigenId,
    required String llibreDestiId,
  }) async {
    final cataleg = await carregarCataleg();
    final origenIndex = cataleg.indexWhere((item) => item.id == llibreOrigenId);
    final destiIndex = cataleg.indexWhere((item) => item.id == llibreDestiId);

    if (origenIndex == -1 || destiIndex == -1) {
      return null;
    }

    if (llibreOrigenId == llibreDestiId) {
      return cataleg[destiIndex];
    }

    final origen = cataleg[origenIndex];
    final desti = cataleg[destiIndex];
    final ara = DateTime.now().toIso8601String();

    final fusionat = desti.copyWith(
      titol: _textComplet(desti.titol, origen.titol),
      subtitol: _textComplet(desti.subtitol, origen.subtitol),
      autor: _textComplet(desti.autor, origen.autor),
      editorial: _textComplet(desti.editorial, origen.editorial),
      isbn: _textComplet(desti.isbn, origen.isbn),
      anyPublicacio: _textComplet(desti.anyPublicacio, origen.anyPublicacio),
      idioma: _textComplet(desti.idioma, origen.idioma),
      sinopsi: _textComplet(desti.sinopsi, origen.sinopsi),
      portadaUrl: _textComplet(desti.portadaUrl, origen.portadaUrl),
      portadaLocalPath: _textComplet(
        desti.portadaLocalPath,
        origen.portadaLocalPath,
      ),
      portadaBase64: _textComplet(desti.portadaBase64, origen.portadaBase64),
      pagines: desti.pagines > 0 ? desti.pagines : origen.pagines,
      etiquetes: {...desti.etiquetes, ...origen.etiquetes}.toList(),
      totalRessenyes: desti.totalRessenyes + origen.totalRessenyes,
      sumaValoracions: desti.sumaValoracions + origen.sumaValoracions,
      pendentRevisio: desti.pendentRevisio && origen.pendentRevisio,
      seguimentActiu: desti.seguimentActiu || origen.seguimentActiu,
      actiu: true,
      dataActualitzacio: ara,
    );

    cataleg[destiIndex] = fusionat;
    cataleg[origenIndex] = origen.copyWith(
      actiu: false,
      dataActualitzacio: ara,
    );

    await guardarCataleg(cataleg);
    return fusionat;
  }

  static Future<void> incorporarRessenyaValidada(Llibre llibre) async {
    if (llibre.valoracio <= 0) {
      return;
    }

    final cataleg = await carregarCataleg();
    final llibreCataleg = await obtenirOCrearDesDeLectura(llibre);

    final index = cataleg.indexWhere((item) => item.id == llibreCataleg.id);

    final actualitzat = llibreCataleg.copyWith(
      totalRessenyes: llibreCataleg.totalRessenyes + 1,
      sumaValoracions: llibreCataleg.sumaValoracions + llibre.valoracio,
    );

    if (index == -1) {
      cataleg.add(actualitzat);
    } else {
      cataleg[index] = actualitzat;
    }

    await guardarCataleg(cataleg);
  }

  static Future<List<Llibre>> carregarLecturesClasse(
    ClasseLectora classe,
  ) async {
    final llibres = <Llibre>[];
    final claus = <String>{};

    for (final alumne in classe.alumnes) {
      final llibresAlumne = await LlibresStorageService.carregarLlibres(
        alumne.codiAcces,
      );

      for (final llibre in llibresAlumne) {
        _afegirSenseDuplicar(
          llibres,
          claus,
          llibre.copyWith(
            codiClasse: classe.codi,
            alumneId: alumne.idLlista,
            alumneEtiqueta: alumne.etiqueta,
            codiAcces: alumne.codiAcces,
          ),
        );
      }
    }

    final llibresAntics = await LlibresStorageService.carregarLlibres(
      classe.codi,
    );

    for (final llibre in llibresAntics) {
      _afegirSenseDuplicar(
        llibres,
        claus,
        llibre.copyWith(codiClasse: classe.codi),
      );
    }

    return llibres;
  }

  static Future<List<Llibre>> carregarLecturesValidadesClasse(
    ClasseLectora classe,
  ) async {
    final lectures = await carregarLecturesClasse(classe);

    return lectures
        .where((llibre) => llibre.validacio == LlibreValidacio.validat)
        .toList();
  }

  static Future<List<Llibre>> carregarLecturesValidadesGlobals() async {
    final classes = await ClassesStorageService.carregarClasses();
    final codis = <String>{};
    final lectures = <Llibre>[];
    final claus = <String>{};

    for (final classe in classes) {
      if (classe.codi.trim().isNotEmpty) {
        codis.add(classe.codi.trim());
      }

      for (final alumne in classe.alumnes) {
        if (alumne.codiAcces.trim().isNotEmpty) {
          codis.add(alumne.codiAcces.trim());
        }
      }
    }

    for (final codi in codis) {
      final lecturesCodi = await LlibresStorageService.carregarLlibres(codi);

      for (final lectura in lecturesCodi) {
        if (lectura.validacio != LlibreValidacio.validat) {
          continue;
        }

        _afegirSenseDuplicar(lectures, claus, lectura);
      }
    }

    return lectures;
  }

  static bool lecturaCorresponALlibre({
    required Llibre lectura,
    required LlibreCataleg llibre,
  }) {
    if (lectura.llibreId.isNotEmpty && lectura.llibreId == llibre.id) {
      return true;
    }

    return _mateixLlibre(
      titolA: lectura.titol,
      autorA: lectura.autor,
      titolB: llibre.titol,
      autorB: llibre.autor,
    );
  }

  static Future<int> substituirLlibreEnLectures({
    required LlibreCataleg origen,
    required LlibreCataleg desti,
  }) {
    return LlibresStorageService.substituirLlibreEnLectures(
      origen: origen,
      desti: desti,
    );
  }

  static String _clauLectura(Llibre llibre) {
    return [
      llibre.codiAcces,
      llibre.alumneId,
      llibre.llibreId,
      normalitzarText(llibre.titol),
      normalitzarText(llibre.autor),
      llibre.pagines,
      llibre.dataAfegit,
      llibre.dataActualitzacio,
    ].join('|');
  }

  static void _afegirSenseDuplicar(
    List<Llibre> llibres,
    Set<String> claus,
    Llibre llibre,
  ) {
    final clau = _clauLectura(llibre);

    if (claus.add(clau)) {
      llibres.add(llibre);
    }
  }

  static bool _mateixLlibre({
    required String titolA,
    required String autorA,
    required String titolB,
    required String autorB,
  }) {
    return normalitzarText(titolA) == normalitzarText(titolB) &&
        normalitzarText(autorA) == normalitzarText(autorB);
  }

  static int _scoreCerca(LlibreCataleg llibre, String query) {
    final titol = normalitzarText(llibre.titol);
    final subtitol = normalitzarText(llibre.subtitol);
    final autor = normalitzarText(llibre.autor);
    final editorial = normalitzarText(llibre.editorial);
    final isbn = normalitzarText(llibre.isbn);

    if (isbn == query && isbn.isNotEmpty) {
      return 0;
    }

    if (titol == query) {
      return 1;
    }

    if (titol.startsWith(query)) {
      return 2;
    }

    if (subtitol.startsWith(query) || autor.startsWith(query)) {
      return 3;
    }

    if (editorial.startsWith(query)) {
      return 4;
    }

    if (!llibre.actiu) {
      return 8;
    }

    if (llibre.pendentRevisio) {
      return 6;
    }

    return 5;
  }

  static String _textComplet(String preferit, String alternativa) {
    if (preferit.trim().isNotEmpty) {
      return preferit;
    }

    return alternativa;
  }

  static String _generarId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();

    final part = List.generate(
      14,
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    return 'llibre_$part';
  }
}
