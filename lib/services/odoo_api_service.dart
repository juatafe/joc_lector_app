import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../models/odoo_sync.dart';
import '../models/repte_lector.dart';
import 'api_client.dart';
import 'auth_storage_service.dart';
import 'odoo_backend_config_service.dart';

class OdooApiService {
  OdooApiService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<bool> health() async {
    final data = await _post('/joc_lector/api/health');
    await OdooBackendConfigService.marcarConnexioOk();

    return data['ok'] as bool? ?? true;
  }

  Future<AccesAlumneOdoo> entrarClasse({
    required String codiClasse,
    required String appUid,
    String codiAlumne = '',
    String nomVisible = '',
    bool? privacyAccepted,
    String? privacyVersion,
  }) async {
    final codiClasseNet = codiClasse.trim().toUpperCase();
    final codiAlumneNet = codiAlumne.trim().toUpperCase();

    final data = await _post(
      '/joc_lector/api/alumne/entrar_classe',
      body: {
        'codi_classe': codiClasseNet,
        if (codiAlumneNet.isNotEmpty) 'codi_alumne': codiAlumneNet,
        if (codiAlumneNet.isNotEmpty) 'student_code': codiAlumneNet,
        if (codiAlumneNet.isNotEmpty) 'codi': codiAlumneNet,
        'app_uid': appUid,
        if (nomVisible.trim().isNotEmpty) 'nom_visible': nomVisible.trim(),
        if (privacyAccepted != null) 'privacyAccepted': privacyAccepted,
        if (privacyAccepted != null) 'privacy_accepted': privacyAccepted,
        if (privacyVersion != null && privacyVersion.trim().isNotEmpty)
          'privacyVersion': privacyVersion.trim(),
        if (privacyVersion != null && privacyVersion.trim().isNotEmpty)
          'privacy_version': privacyVersion.trim(),
      },
    );

    return AccesAlumneOdoo.fromJson(data);
  }

  Future<OdooSyncLecturesResult> sincronitzarLectures({
    required String token,
    required String appUid,
    required List<Llibre> lectures,
  }) async {
    final data = await _post(
      '/joc_lector/api/sync/lectures',
      token: token,
      body: {
        'token': token,
        'app_uid': appUid,
        'lectures': lectures.map(_lecturaPayload).toList(),
      },
    );

    return OdooSyncLecturesResult.fromJson(data);
  }

  Future<void> tancarSessioAlumne(String token) async {
    if (token.trim().isEmpty) return;
    await _post('/joc_lector/api/alumne/logout', token: token);
  }

  Future<List<Llibre>> carregarPassaport({
    required String token,
    required String appUid,
  }) async {
    final data = await _post(
      '/joc_lector/api/alumne/passaport',
      token: token,
      body: {'token': token, 'app_uid': appUid},
    );

    final rawLectures = data['lectures'] ?? data['passaport'] ?? const [];

    if (rawLectures is! List) {
      return const [];
    }

    return rawLectures
        .whereType<Map>()
        .map((item) => Llibre.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<LlibreCataleg>> carregarCataleg() async {
    final data = await _post('/joc_lector/api/cataleg');
    final rawCataleg = data['cataleg'] ?? data['llibres'] ?? const [];

    if (rawCataleg is! List) {
      return const [];
    }

    return rawCataleg
        .whereType<Map>()
        .map((item) => LlibreCataleg.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<RepteLector>> carregarReptesProfessor({
    required String codiClasse,
    String classeId = '',
  }) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    final data = await _post(
      '/joc_lector/api/professor/reptes',
      token: token,
      body: {
        if (token.isNotEmpty) 'token_docent': token,
        if (token.isNotEmpty) 'docent_token': token,
        if (codiClasse.trim().isNotEmpty) 'codi_classe': codiClasse.trim(),
        if (codiClasse.trim().isNotEmpty) 'class_code': codiClasse.trim(),
        if (classeId.trim().isNotEmpty) 'classe_id': classeId.trim(),
        if (classeId.trim().isNotEmpty) 'class_id': classeId.trim(),
      },
    );

    return _readReptes(data);
  }

  Future<RepteLector> guardarRepteProfessor(RepteLector repte) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    final data = await _post(
      '/joc_lector/api/professor/repte/guardar',
      token: token,
      body: {
        if (token.isNotEmpty) 'token_docent': token,
        if (token.isNotEmpty) 'docent_token': token,
        ..._reptePayload(repte),
      },
    );

    final rawRepte = data['repte'] ?? data['challenge'] ?? data['data'];
    if (rawRepte is Map) {
      return RepteLector.fromJson(Map<String, dynamic>.from(rawRepte));
    }

    return repte;
  }

  Future<void> eliminarRepteProfessor(String repteId) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    await _post(
      '/joc_lector/api/professor/repte/eliminar',
      token: token,
      body: {
        if (token.isNotEmpty) 'token_docent': token,
        if (token.isNotEmpty) 'docent_token': token,
        'id': repteId,
        'repte_id': repteId,
      },
    );
  }

  Future<Uri> uriPdfRepteProfessor(String repteId) async {
    final state = await OdooBackendConfigService.carregar();
    final token = await AuthStorageService.carregarToken() ?? '';
    final base = state.baseUrl.trim().replaceFirst(RegExp(r'/$'), '');
    if (base.isEmpty || token.isEmpty) {
      throw const ApiClientException(
        'No s’ha pogut preparar el cartó. Torna-ho a provar.',
      );
    }
    return Uri.parse(
      '$base/joc_lector/api/professor/repte/$repteId/pdf',
    ).replace(queryParameters: {'token_docent': token, 'individual': '1'});
  }

  Future<void> enviarPdfRepteProfessor({
    required String repteId,
    required String email,
  }) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    await _post(
      '/joc_lector/api/professor/repte/$repteId/email',
      token: token,
      body: {
        if (token.isNotEmpty) 'token_docent': token,
        'email': email.trim(),
      },
    );
  }

  Future<List<RepteLector>> carregarReptesAlumne({
    required String token,
    required String appUid,
    String codiClasse = '',
  }) async {
    final data = await _post(
      '/joc_lector/api/alumne/reptes',
      token: token,
      body: {
        'token': token,
        'app_uid': appUid,
        if (codiClasse.trim().isNotEmpty) 'codi_classe': codiClasse.trim(),
        if (codiClasse.trim().isNotEmpty) 'class_code': codiClasse.trim(),
      },
    );

    return _readReptes(data);
  }

  Future<RepteLector> vincularLecturaCasella({
    required String token,
    required String appUid,
    required String repteId,
    required String casellaId,
    required String lecturaId,
  }) async {
    final data = await _post(
      '/joc_lector/api/alumne/repte/casella/vincular',
      token: token,
      body: {
        'token': token,
        'app_uid': appUid,
        'repte_id': repteId,
        'casella_id': casellaId,
        'lectura_id': lecturaId,
      },
    );
    final raw = data['repte'];
    if (raw is! Map) {
      throw const ApiClientException('No s’ha pogut actualitzar la casella.');
    }
    return RepteLector.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<OdooRankingMeu> carregarRankingMeu({
    required String token,
    required String appUid,
  }) async {
    final data = await _post(
      '/joc_lector/api/alumne/classificacio',
      token: token,
      body: {'token': token, 'app_uid': appUid},
    );

    return OdooRankingMeu.fromJson(data);
  }

  Future<OdooRankingMeu> carregarResumPunts({
    required String token,
    required String appUid,
  }) async {
    final data = await _post(
      '/joc_lector/api/alumne/punts/resum',
      token: token,
      body: {'token': token, 'app_uid': appUid},
    );
    return OdooRankingMeu.fromJson(data);
  }

  Future<Map<String, dynamic>> carregarClassificacioProfessor({
    required String codiClasse,
    String studentId = '',
  }) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    return _post(
      '/joc_lector/api/professor/classe/classificacio',
      token: token,
      body: {
        'token_docent': token,
        'codi_classe': codiClasse,
        if (studentId.isNotEmpty) 'student_id': studentId,
      },
    );
  }

  Future<Map<String, dynamic>> importarPassaportAnterior({
    required String token,
    required String appUid,
    String centre = '',
    String anyAcademic = '',
    required String codiImportacio,
  }) {
    final centreNet = centre.trim();
    final anyNet = anyAcademic.trim();
    final codiNet = codiImportacio.trim();

    return _post(
      '/joc_lector/api/alumne/importar_passaport',
      token: token,
      body: {
        'token': token,
        'app_uid': appUid,
        if (centreNet.isNotEmpty) 'centre': centreNet,
        if (centreNet.isNotEmpty) 'centre_codi': centreNet,
        if (centreNet.isNotEmpty) 'codi_centre': centreNet,
        if (anyNet.isNotEmpty) 'any_academic': anyNet,
        if (anyNet.isNotEmpty) 'curs_academic': anyNet,
        if (anyNet.isNotEmpty) 'academic_year': anyNet,
        'codi_importacio': codiNet,
        'codi': codiNet,
        'import_code': codiNet,
      },
    );
  }

  Future<List<Map<String, dynamic>>> buscarLlibresExterns({
    String? isbn,
    String? title,
    String? author,
    String? query,
    int maxResults = 5,
  }) async {
    final data = await _post(
      '/joc_lector/api/books/lookup',
      body: {
        if (isbn != null && isbn.isNotEmpty) 'isbn': isbn,
        if (title != null && title.isNotEmpty) 'title': title,
        if (author != null && author.isNotEmpty) 'author': author,
        if (query != null && query.isNotEmpty) 'q': query,
        'max': maxResults,
      },
    );

    final results = data['results'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  Future<LlibreCataleg> guardarLlibreCataleg(LlibreCataleg llibre) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    final serverId = int.tryParse(llibre.id);
    final data = await _post(
      '/joc_lector/api/professor/llibre/guardar',
      token: token,
      body: {
        if (serverId != null) 'id': serverId,
        if (serverId != null) 'llibre_id': serverId,
        if (serverId != null) 'llibreId': serverId,
        'titol': llibre.titol,
        'name': llibre.titol,
        'autor': llibre.autor,
        'isbn': llibre.isbn,
        'editorial': llibre.editorial,
        'pagines': llibre.pagines,
        'pages': llibre.pagines,
        'anyPublicacio': llibre.anyPublicacio,
        'idioma': llibre.idioma,
        'etiquetes': llibre.etiquetes,
        'tags': llibre.etiquetes,
        'sinopsi': llibre.sinopsi,
        'resum': llibre.sinopsi,
        'portadaUrl': llibre.portadaUrl,
        'portada_url': llibre.portadaUrl,
        'actiu': llibre.actiu,
        'active': llibre.actiu,
      },
    );

    final raw = data['llibre'] ?? data['book'] ?? data['data'];
    if (raw is Map) {
      return LlibreCataleg.fromJson(Map<String, dynamic>.from(raw));
    }

    return llibre;
  }

  Future<void> eliminarLlibreCataleg(String llibreId) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    await _post(
      '/joc_lector/api/professor/llibre/eliminar',
      token: token,
      body: {'id': llibreId, 'llibre_id': llibreId, 'llibreId': llibreId},
    );
  }

  Future<void> proposarEliminarLlibreCataleg({
    required String llibreId,
    required String motiu,
  }) async {
    final token = await AuthStorageService.carregarToken() ?? '';
    await _post(
      '/joc_lector/api/professor/llibre/proposar_eliminar',
      token: token,
      body: {
        'id': llibreId,
        'llibre_id': llibreId,
        'llibreId': llibreId,
        'motiu': motiu,
        'reason': motiu,
      },
    );
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    Map<String, dynamic> body = const {},
    String token = '',
  }) async {
    final state = await OdooBackendConfigService.carregar();
    final base = state.baseUrl.trim();

    if (base.isEmpty) {
      throw const ApiClientException(
        'No s’ha pogut connectar amb Joc Lector. Comprova la connexió i torna-ho a provar.',
      );
    }

    final normalizedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.trim().isNotEmpty) 'Authorization': 'Bearer ${token.trim()}',
    };

    final response = await _httpClient.post(
      Uri.parse('$normalizedBase$normalizedPath'),
      headers: headers,
      body: jsonEncode(body),
    );

    final data = _decode(response);
    await OdooBackendConfigService.marcarConnexioOk();

    return data;
  }

  Map<String, dynamic> _decode(http.Response response) {
    final rawBody = response.body.trim();
    final decoded = rawBody.isEmpty ? <String, dynamic>{} : jsonDecode(rawBody);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'No s’ha pogut completar l’operació. Torna-ho a provar.';

      if (decoded is Map && decoded['message'] is String) {
        message = decoded['message'] as String;
      }

      throw ApiClientException(message, statusCode: response.statusCode);
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'data': decoded};
  }

  Map<String, dynamic> _lecturaPayload(Llibre lectura) {
    return {
      'clientUid': lectura.clientUid,
      'serverId': lectura.serverId,
      'llibreId': lectura.llibreId,
      'isbn': lectura.isbn,
      'titol': lectura.titol,
      'autor': lectura.autor,
      'estat': _estatServidor(lectura.estat),
      'estatApp': _estatApp(lectura.estat),
      'dataInici': lectura.dataInici,
      'dataFi': lectura.dataFi,
      'valoracio': lectura.valoracio,
      'ressenya': lectura.ressenya,
      'evidencia': {
        'resum': lectura.evidenciaResum,
        'escena': lectura.evidenciaEscena,
        'personatge': lectura.evidenciaPersonatge,
        'opinio': lectura.evidenciaOpinio,
      },
      'visiblePublicament': lectura.visiblePublicament,
      'estatValidacio': lectura.validacio,
      'updatedAt': lectura.dataActualitzacio,
    };
  }

  List<RepteLector> _readReptes(Map<String, dynamic> data) {
    final nestedData = data['data'];
    final rawReptes =
        data['reptes'] ??
        data['challenges'] ??
        data['items'] ??
        (nestedData is Map
            ? nestedData['reptes'] ??
                  nestedData['challenges'] ??
                  nestedData['items']
            : nestedData);

    if (rawReptes is! List) {
      return const [];
    }

    return rawReptes
        .whereType<Map>()
        .map((item) => RepteLector.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Map<String, dynamic> _reptePayload(RepteLector repte) {
    final parsedId = int.tryParse(repte.id);
    final serverId = parsedId != null && repte.id.length < 10 ? parsedId : null;
    return {
      if (serverId != null) 'id': serverId,
      if (serverId != null) 'repte_id': serverId,
      if (serverId == null) 'client_id': repte.id,
      'titol': repte.titol,
      'name': repte.titol,
      'descripcio': repte.descripcio,
      'description': repte.descripcio,
      'tipus': repte.tipus,
      'type': repte.tipus,
      'objectiu': repte.objectiu,
      'codi_classe': repte.codiClasse,
      'class_code': repte.codiClasse,
      'data_inici': repte.dataInici,
      'data_fi': repte.dataFi,
      'actiu': repte.actiu,
      'status': repte.status,
      'mode_completat': repte.modeCompletat,
      'bingo_rows': repte.bingoRows,
      'bingo_columns': repte.bingoColumns,
      'bingo_line_enabled': repte.bingoLineEnabled,
      'bingo_line_points': repte.bingoLinePoints,
      'bingo_line_award_mode': repte.bingoLineAwardMode,
      'bingo_line_scope': repte.bingoLineScope,
      'bingo_full_enabled': repte.bingoFullEnabled,
      'bingo_full_points': repte.bingoFullPoints,
      'bingo_full_award_mode': repte.bingoFullAwardMode,
      'bingo_full_scope': repte.bingoFullScope,
      'bingo_line_rows': repte.bingoLineRows,
      'bingo_line_columns': repte.bingoLineColumns,
      'bingo_line_diagonals': repte.bingoLineDiagonals,
      'llibre_ids': repte.llibresObjectiuIds,
      'llibres': repte.llibresObjectiu
          .map((llibre) => llibre.toJson())
          .toList(),
      'bingo_caselles': repte.bingoCaselles
          .map((casella) => casella.toJson())
          .toList(),
      'fites': repte.fites.map((fita) => fita.toJson()).toList(),
      'etiquetes': repte.etiquetesObjectiu,
      'readings_per_category': repte.readingsPerCategory,
    };
  }

  String _estatServidor(String estat) {
    switch (LlibreEstat.normalitzar(estat)) {
      case LlibreEstat.llegint:
        return 'reading';
      case LlibreEstat.llegit:
        return 'finished';
      case LlibreEstat.abandonat:
        return 'abandoned';
      case LlibreEstat.perLlegir:
      default:
        return 'pending';
    }
  }

  String _estatApp(String estat) {
    switch (LlibreEstat.normalitzar(estat)) {
      case LlibreEstat.llegint:
        return 'llegint';
      case LlibreEstat.llegit:
        return 'acabat';
      case LlibreEstat.abandonat:
        return 'abandonat';
      case LlibreEstat.perLlegir:
      default:
        return 'pendent';
    }
  }
}
