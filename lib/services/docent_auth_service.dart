import '../models/docent_session.dart';
import '../models/classe_lectora.dart';
import 'api_client.dart';
import 'auth_storage_service.dart';

class DocentAuthService {
  const DocentAuthService({this.client = const ApiClient()});

  final ApiClient client;

  Future<void> demanarCodi(String email) async {
    final emailNet = email.trim();

    _validaEmail(emailNet);

    final data = await _postFirst(
      const [
        '/joc_lector/api/professor/demanar_codi',
        '/joc_lector/api/professor/enviar_codi',
        '/joc_lector/api/docent/demanar_codi',
        '/joc_lector/api/docent/enviar_codi',
      ],
      body: {
        'email': emailNet,
        'professor_email': emailNet,
        'email_professional': emailNet,
        'teacher_email': emailNet,
      },
    );

    _ensureOk(data);
  }

  Future<void> demanarCodiAcces(String email) {
    return demanarCodi(email);
  }

  Future<DocentSession> verificarCodi({
    required String email,
    required String codi,
  }) async {
    final emailNet = email.trim();
    final codiNet = codi.trim();

    _validaEmail(emailNet);

    final data = await _postFirst(
      const [
        '/joc_lector/api/professor/verificar_codi',
        '/joc_lector/api/professor/login_codi',
        '/joc_lector/api/docent/verificar_codi',
        '/joc_lector/api/docent/login_codi',
      ],
      body: {
        'email': emailNet,
        'professor_email': emailNet,
        'email_professional': emailNet,
        'teacher_email': emailNet,
        'codi': codiNet,
        'code': codiNet,
        'verification_code': codiNet,
      },
    );

    _ensureOk(data);

    final session = DocentSession(
      accessToken: _readToken(data),
      docentId: _readInt(_nested(data, const ['professor', 'docent', 'user'])),
      centreId: _readInt(_nested(data, const ['centre'])),
      email: _readString(
        data['email'] ??
            _nestedValue(data, const ['professor', 'email']) ??
            _nestedValue(data, const ['docent', 'email']) ??
            emailNet,
      ),
      rol: _readString(
        data['rol'] ??
            data['role'] ??
            _nestedValue(data, const ['professor', 'rol']) ??
            'docent',
      ),
      dataLogin: DateTime.now().toIso8601String(),
    );

    if (session.accessToken.trim().isEmpty) {
      throw const ApiClientException('No s’ha rebut cap token docent.');
    }

    await AuthStorageService.guardarSessio(session);

    return session;
  }

  Future<DocentSession?> carregarSessio() {
    return AuthStorageService.carregarSessio();
  }

  Future<DocentSession?> sessioActual() {
    return AuthStorageService.carregarSessio();
  }

  Future<void> tancarSessio() {
    return AuthStorageService.eliminarSessio();
  }

  Future<void> validarLectura({
    required String lecturaId,
    required String decisio,
    required bool visiblePublicament,
    String comentari = '',
  }) async {
    if (lecturaId.trim().isEmpty) {
      throw const ApiClientException('No s’ha pogut identificar la lectura.');
    }
    final data = await client.postJson(
      '/joc_lector/api/professor/validar_lectura',
      autenticat: true,
      body: {
        'lectura_id': lecturaId.trim(),
        'decisio': decisio,
        'visible_publicament': visiblePublicament,
        'publication_confirmed': visiblePublicament,
        if (comentari.trim().isNotEmpty) 'comentari': comentari.trim(),
      },
    );
    _ensureOk(data);
  }

  Future<void> reenviarCredencialsClasse({
    required String codiClasse,
    String classeId = '',
  }) async {
    final codiNet = codiClasse.trim();
    final classeIdNet = classeId.trim();

    if (codiNet.isEmpty && classeIdNet.isEmpty) {
      throw const ApiClientException('No s’ha pogut identificar la classe.');
    }

    final body = {
      if (classeIdNet.isNotEmpty) 'classe_id': classeIdNet,
      if (classeIdNet.isNotEmpty) 'classeId': classeIdNet,
      if (classeIdNet.isNotEmpty) 'class_id': classeIdNet,
      if (classeIdNet.isNotEmpty) 'server_id': classeIdNet,
      if (classeIdNet.isNotEmpty) 'serverId': classeIdNet,
      if (codiNet.isNotEmpty) 'codi_classe': codiNet,
      if (codiNet.isNotEmpty) 'codi_acces': codiNet,
      if (codiNet.isNotEmpty) 'class_code': codiNet,
    };

    final data = await client.postJson(
      '/joc_lector/api/professor/classe/credencials/reenviar',
      body: body,
      autenticat: true,
    );

    _ensureOk(data);
  }

  Future<ClasseLectora> crearClasse({
    required String nom,
    required String curs,
    required int nombreAlumnes,
    String centreId = '',
    String codiLocal = '',
    List<Map<String, dynamic>> alumnesPayload = const [],
  }) async {
    final nomNet = nom.trim();
    final cursNet = curs.trim();
    final centreNet = centreId.trim();
    final codiNet = codiLocal.trim();

    if (nomNet.isEmpty || cursNet.isEmpty || nombreAlumnes <= 0) {
      throw const ApiClientException('Completa les dades de la classe.');
    }

    final sessio = await AuthStorageService.carregarSessio();
    final token = sessio?.accessToken.trim() ?? '';

    final data = await client.postJson(
      '/joc_lector/api/docent/classes',
      body: {
        if (token.isNotEmpty) 'token_docent': token,
        if (token.isNotEmpty) 'docent_token': token,
        if (centreNet.isNotEmpty) 'centre_id': centreNet,
        if (centreNet.isNotEmpty) 'centreId': centreNet,
        if (codiNet.isNotEmpty) 'codi': codiNet,
        if (codiNet.isNotEmpty) 'class_code': codiNet,
        if (codiNet.isNotEmpty) 'codi_classe': codiNet,
        'nom': nomNet,
        'name': nomNet,
        'curs_grup': cursNet,
        'curs': cursNet,
        'course': cursNet,
        'nombre_alumnes': nombreAlumnes,
        'alumne_count': nombreAlumnes,
        'students_count': nombreAlumnes,
        if (alumnesPayload.isNotEmpty) 'alumnes': alumnesPayload,
        if (alumnesPayload.isNotEmpty) 'students': alumnesPayload,
      },
      autenticat: true,
    );

    final rawClasse =
        _asMap(data['classe']) ?? _asMap(data['class']) ?? _asMap(data['data']);

    if (rawClasse == null) {
      _ensureOk(data);
      throw const ApiClientException(
        'No s’ha pogut recuperar la classe. Torna-ho a provar.',
      );
    }

    final classe = ClasseLectora.fromJson(rawClasse);
    final rawAlumnes = data['alumnes'] ?? data['students'];

    if (classe.alumnes.isNotEmpty || rawAlumnes is! List) {
      return classe;
    }

    final alumnes = rawAlumnes
        .whereType<Map>()
        .map((item) => AlumneClasse.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    return classe.copyWith(
      alumnes: alumnes,
      alumneCount: alumnes.isNotEmpty ? alumnes.length : classe.alumneCount,
    );
  }

  Future<List<ClasseLectora>> carregarClassesProfessor() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final data = await client.getJson(
      '/joc_lector/api/professor/classes?_ts=$timestamp',
      autenticat: true,
    );

    _ensureOk(data);

    final rawClasses = data['classes'];
    if (rawClasses is! List) {
      return const [];
    }

    return rawClasses
        .whereType<Map>()
        .map((item) => ClasseLectora.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> eliminarClasse({
    required String classeId,
    String codiClasse = '',
  }) async {
    final classeIdNet = classeId.trim();
    final codiNet = codiClasse.trim();

    if (classeIdNet.isEmpty) {
      throw const ApiClientException(
        'Esta classe no té un identificador vàlid del servidor. Actualitza la llista.',
      );
    }

    final body = <String, dynamic>{};
    if (classeIdNet.isNotEmpty) {
      body['classe_id'] = classeIdNet;
      body['classeId'] = classeIdNet;
      body['server_id'] = classeIdNet;
      body['serverId'] = classeIdNet;
    }
    if (codiNet.isNotEmpty) {
      body['codi_classe'] = codiNet;
      body['codi_acces'] = codiNet;
    }

    final data = await client.postJson(
      '/joc_lector/api/professor/classe/eliminar',
      body: body,
      autenticat: true,
    );

    _ensureOk(data);
  }

  Future<List<AlumneClasse>> carregarAlumnesClasse({
    required String classeId,
    String codiClasse = '',
  }) async {
    final body = <String, dynamic>{};
    if (classeId.isNotEmpty) {
      body['classe_id'] = classeId;
      body['server_id'] = classeId;
    }
    if (codiClasse.isNotEmpty) {
      body['codi_classe'] = codiClasse;
      body['codi_acces'] = codiClasse;
    }

    try {
      final data = await client.postJson(
        '/joc_lector/api/professor/classe/alumnes',
        body: body,
        autenticat: true,
      );

      if (data['ok'] != true) return const [];

      final rawAlumnes = data['alumnes'];
      if (rawAlumnes is! List) return const [];

      return rawAlumnes
          .whereType<Map>()
          .map((item) => AlumneClasse.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  void _validaEmail(String email) {
    if (email.isEmpty || !email.contains('@')) {
      throw const ApiClientException('Escriu un correu vàlid.');
    }
  }

  Future<Map<String, dynamic>> _postFirst(
    List<String> paths, {
    required Map<String, dynamic> body,
  }) async {
    ApiClientException? lastError;

    for (final path in paths) {
      try {
        return await client.postJson(path, body: body);
      } on ApiClientException catch (error) {
        lastError = error;

        if (error.statusCode != 404 && error.statusCode != 405) {
          rethrow;
        }
      }
    }

    if (lastError != null &&
        (lastError.statusCode == 404 || lastError.statusCode == 405)) {
      throw const ApiClientException(
        'L’enviament de codis docents estarà disponible pròximament.',
      );
    }

    throw lastError ??
        const ApiClientException(
          'L’enviament de codis docents estarà disponible pròximament.',
        );
  }

  void _ensureOk(Map<String, dynamic> data) {
    if (data['ok'] == true || data['success'] == true) {
      return;
    }

    final status = _readString(data['status']).trim().toLowerCase();
    if (status == 'ok' || status == 'success' || status == 'done') {
      return;
    }

    final message = _messageBackend(data);
    throw ApiClientException(
      message.isEmpty ? 'No s’ha pogut completar l’operació docent.' : message,
    );
  }

  String _messageBackend(Map<String, dynamic> data) {
    final message = _readString(data['message']).trim();
    if (message.isNotEmpty) {
      return message;
    }

    final detail = _readString(data['detail']).trim();
    if (detail.isNotEmpty) {
      return detail;
    }

    final error = data['error'];
    if (error is String) {
      return error.trim();
    }

    if (error is Map) {
      final errorMap = Map<String, dynamic>.from(error);
      final nested = _readString(errorMap['message']).trim();
      if (nested.isNotEmpty) {
        return nested;
      }

      return _readString(errorMap['detail']).trim();
    }

    return '';
  }

  String _readToken(Map<String, dynamic> data) {
    final token = _readString(
      data['access_token'] ??
          data['token'] ??
          data['docent_token'] ??
          data['professor_token'],
    ).trim();

    if (token.isNotEmpty && !token.startsWith('{')) {
      return _normalizeBearerToken(token);
    }

    final tokenMap = _asMap(data['token']) ?? _asMap(data['docent_token']);
    return _normalizeBearerToken(
      _readString(tokenMap?['access_token'] ?? tokenMap?['token']),
    );
  }

  String _normalizeBearerToken(String token) {
    final value = token.trim();

    if (value.toLowerCase().startsWith('bearer ')) {
      return value.substring(7).trim();
    }

    return value;
  }

  dynamic _nestedValue(Map<String, dynamic> data, List<String> path) {
    dynamic current = data;

    for (final key in path) {
      if (current is! Map) {
        return null;
      }

      current = current[key];
    }

    return current;
  }

  Map<String, dynamic>? _nested(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final map = _asMap(data[key]);
      if (map != null) {
        return map;
      }
    }

    return null;
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  int? _readInt(Map<String, dynamic>? data) {
    if (data == null) {
      return null;
    }

    final value = data['id'] ?? data['user_id'] ?? data['professor_id'];

    if (value is int) {
      return value;
    }

    return int.tryParse(_readString(value));
  }

  String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
  }
}
