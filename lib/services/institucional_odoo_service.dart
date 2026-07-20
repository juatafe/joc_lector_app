import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/centre_admin_session.dart';
import '../models/centre_lector.dart';
import 'api_client.dart';
import 'privacy_consent_service.dart';

enum ProfessorInvitationStatus { pending, accepted, expired, invalid }

class ProfessorInvitationActionResult {
  const ProfessorInvitationActionResult({
    required this.status,
    required this.message,
    this.statusCode,
  });

  final ProfessorInvitationStatus status;
  final String message;
  final int? statusCode;
}

class InstitucionalOdooService {
  InstitucionalOdooService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<Map<String, dynamic>> registrarCentre({
    required String nomCentre,
    required String correuOficial,
    required String municipi,
    required String nomTic,
    required String emailTic,
    required bool privacyAccepted,
    required String privacyVersion,
  }) {
    final versio = privacyVersion.trim().isEmpty
        ? PrivacyConsentService.defaultPrivacyVersion
        : privacyVersion.trim();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/registrar',
      allowConflictResponse: true,
      body: {
        'nom_centre': nomCentre.trim(),
        'nom': nomCentre.trim(),
        'name': nomCentre.trim(),
        'correu_oficial': correuOficial.trim().toLowerCase(),
        'email_oficial': correuOficial.trim().toLowerCase(),
        'email': correuOficial.trim().toLowerCase(),
        'municipi': municipi.trim(),
        'nom_tic': nomTic.trim(),
        'tic_nom': nomTic.trim(),
        'persona_tic': nomTic.trim(),
        'email_tic': emailTic.trim().toLowerCase(),
        'tic_email': emailTic.trim().toLowerCase(),
        'correu_tic': emailTic.trim().toLowerCase(),
        'privacyAccepted': privacyAccepted,
        'privacy_accepted': privacyAccepted,
        'privacyVersion': versio,
        'privacy_version': versio,
      },
    );
  }

  Future<String> obtenirVersioPrivacitatActiva() async {
    try {
      final data = await _request(
        method: 'GET',
        path: '/joc_lector/api/legal/privacitat',
      );

      final version = _readString(
        data['privacyVersion'] ??
            data['privacy_version'] ??
            data['version'] ??
            data['current_version'],
      ).trim();

      if (version.isNotEmpty) {
        return version;
      }

      final nestedData = _readMap(data['data']) ?? const {};
      final nestedVersion = _readString(
        nestedData['privacyVersion'] ??
            nestedData['privacy_version'] ??
            nestedData['version'] ??
            nestedData['current_version'],
      ).trim();

      if (nestedVersion.isNotEmpty) {
        return nestedVersion;
      }
    } catch (_) {
      // Fallback controlat al valor local per defecte.
    }

    return PrivacyConsentService.defaultPrivacyVersion;
  }

  Future<CentreAdminSession> loginAdminCentre({
    required String correuOficial,
    required String codiAdministracio,
  }) async {
    final correu = correuOficial.trim().toLowerCase();
    final codi = codiAdministracio.trim();

    final data = await _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/login',
      body: {
        'correu_oficial': correu,
        'email_oficial': correu,
        'email': correu,
        'codi_administracio': codi,
        'codi_admin': codi,
      },
    );

    final dataMap = _readMap(data['data']) ?? const {};
    final resultMap = _readMap(data['result']) ?? const {};
    final centreMap =
        _readMap(data['centre']) ??
        _readMap(dataMap['centre']) ??
        _readMap(resultMap['centre']) ??
        const {};
    final token = _normalizeBearerToken(
      _firstNestedString(data, const [
            'token_admin_centre',
            'tokenAdminCentre',
            'admin_centre_token',
            'adminCentreToken',
            'centre_admin_token',
            'centreAdminToken',
            'admin_token_centre',
            'adminTokenCentre',
            'token_admin_center',
            'tokenAdminCenter',
            'admin_center_token',
            'adminCenterToken',
            'center_admin_token',
            'centerAdminToken',
            'admin_token_center',
            'adminTokenCenter',
            'centre_admin_access_token',
            'centreAdminAccessToken',
          ]) ??
          _firstNestedString(data, const [
            'token_admin',
            'tokenAdmin',
            'admin_token',
            'adminToken',
            'access_token',
            'accessToken',
            'auth_token',
            'authToken',
            'session_token',
            'sessionToken',
            'bearer',
            'token',
          ]) ??
          '',
    );

    if (token.isEmpty) {
      throw const ApiClientException(
        'No s\'ha rebut un token d\'administració.',
      );
    }

    return CentreAdminSession(
      token: token,
      centreId: _readString(centreMap['id'] ?? data['centre_id']),
      centreNom: _readString(
        centreMap['nom'] ?? centreMap['name'] ?? data['centre_nom'],
      ),
      correuOficial: correu,
      creatAt: DateTime.now().toIso8601String(),
    );
  }

  Future<Map<String, dynamic>> reenviarCodiAdmin({
    required String correuOficial,
  }) {
    final correu = correuOficial.trim().toLowerCase();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/reenviar_codi',
      body: {
        'correu_oficial': correu,
        'email_oficial': correu,
        'email': correu,
      },
    );
  }

  Future<List<CentreLector>> buscarCentres({required String text}) async {
    final query = text.trim();

    if (query.isEmpty) {
      return const [];
    }

    final data = await _request(
      method: 'POST',
      path: '/joc_lector/api/centres/buscar',
      body: {'text': query, 'query': query, 'q': query},
    );

    final rawCentres = data['centres'] ?? data['results'] ?? data['data'] ?? [];

    if (rawCentres is! List) {
      return const [];
    }

    return rawCentres
        .whereType<Map>()
        .map((item) => CentreLector.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, dynamic>> solicitarAccesProfessor({
    required String centreId,
    required String nomProfessor,
    required String emailProfessor,
    required bool privacyAccepted,
    required String privacyVersion,
  }) {
    final nom = nomProfessor.trim();
    final email = emailProfessor.trim().toLowerCase();
    final versio = privacyVersion.trim().isEmpty
        ? PrivacyConsentService.defaultPrivacyVersion
        : privacyVersion.trim();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/professor/solicitar_acces',
      body: {
        'centre_id': centreId,
        'centre': centreId,
        'professor_nom': nom,
        'nom_professor': nom,
        'name': nom,
        'nom': nom,
        'teacher_name': nom,
        'professor_email': email,
        'email_professional': email,
        'email_oficial': email,
        'email': email,
        'teacher_email': email,
        'privacyAccepted': privacyAccepted,
        'privacy_accepted': privacyAccepted,
        'privacyVersion': versio,
        'privacy_version': versio,
      },
    );
  }

  Future<List<Map<String, dynamic>>> carregarSolicitudsPendents({
    required String tokenAdmin,
  }) async {
    final data = await _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/solicituds_pendents',
      token: tokenAdmin,
      body: _tokenAdminBody(tokenAdmin),
    );

    final raw =
        data['solicituds'] ?? data['pendents'] ?? data['items'] ?? const [];

    if (raw is! List) {
      return const [];
    }

    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> carregarDadesCentreAdmin({
    required String tokenAdmin,
  }) async {
    final data = await _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/dades',
      token: tokenAdmin,
      body: _tokenAdminBody(tokenAdmin),
    );

    final centre =
        _readMap(data['centre']) ??
        _readMap(_readMap(data['data'])?['centre']) ??
        _readMap(_readMap(data['result'])?['centre']) ??
        _readMap(data['data']) ??
        _readMap(data['result']);

    if (centre != null && centre.isNotEmpty) {
      return centre;
    }

    return data;
  }

  Future<List<Map<String, dynamic>>> carregarProfessoratVinculat({
    required String tokenAdmin,
  }) async {
    final data = await _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/professorat',
      token: tokenAdmin,
      body: _tokenAdminBody(tokenAdmin),
    );

    final raw =
        data['professorat'] ??
        data['docents'] ??
        data['teachers'] ??
        data['items'] ??
        data['data'] ??
        const [];

    if (raw is! List) {
      return const [];
    }

    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> actualitzarDadesCentreAdmin({
    required String tokenAdmin,
    required String nomCentre,
    required String correuOficial,
    required String municipi,
    required String nomTic,
    required String emailTic,
  }) {
    final nom = nomCentre.trim();
    final emailOficial = correuOficial.trim().toLowerCase();
    final municipiValue = municipi.trim();
    final ticNom = nomTic.trim();
    final ticEmail = emailTic.trim().toLowerCase();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/actualitzar',
      token: tokenAdmin,
      body: {
        ..._tokenAdminBody(tokenAdmin),
        'name': nom,
        'nom_centre': nom,
        'email_oficial': emailOficial,
        'official_email': emailOficial,
        'correu_oficial': emailOficial,
        'municipi': municipiValue,
        'tic_nom': ticNom,
        'persona_tic': ticNom,
        'nom_tic': ticNom,
        'tic_email': ticEmail,
        'email_tic': ticEmail,
      },
    );
  }

  Future<Map<String, dynamic>> convidarProfessorCentre({
    required String tokenAdmin,
    required String emailProfessional,
    String nomProfessor = '',
  }) {
    final email = emailProfessional.trim().toLowerCase();
    final nom = nomProfessor.trim();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/convidar_professor',
      token: tokenAdmin,
      body: {
        ..._tokenAdminBody(tokenAdmin),
        'email_professional': email,
        'email': email,
        'teacher_email': email,
        if (nom.isNotEmpty) 'nom_professor': nom,
        if (nom.isNotEmpty) 'nom': nom,
        if (nom.isNotEmpty) 'teacher_name': nom,
      },
    );
  }

  Future<Map<String, dynamic>> acceptarSolicitudProfessor({
    required String tokenAdmin,
    required String solicitudId,
  }) {
    return _request(
      method: 'POST',
      path: '/joc_lector/api/professor/acceptar_solicitud',
      token: tokenAdmin,
      body: {
        ..._tokenAdminBody(tokenAdmin),
        'solicitud_id': solicitudId,
        'request_id': solicitudId,
        'id': solicitudId,
      },
    );
  }

  Future<Map<String, dynamic>> rebutjarSolicitudProfessor({
    required String tokenAdmin,
    required String solicitudId,
  }) {
    return _request(
      method: 'POST',
      path: '/joc_lector/api/professor/rebutjar_solicitud',
      token: tokenAdmin,
      body: {
        ..._tokenAdminBody(tokenAdmin),
        'solicitud_id': solicitudId,
        'request_id': solicitudId,
        'id': solicitudId,
      },
    );
  }

  Future<Map<String, dynamic>> acceptarSolicitudProfessorAmbToken({
    required String tokenTemporal,
  }) {
    final token = Uri.encodeComponent(tokenTemporal.trim());

    return _request(
      method: 'POST',
      path: '/joc_lector/api/professor/acceptar_solicitud?token=$token',
      body: {
        'token': tokenTemporal.trim(),
        'action_token': tokenTemporal.trim(),
      },
    );
  }

  Future<Map<String, dynamic>> rebutjarSolicitudProfessorAmbToken({
    required String tokenTemporal,
    String motiu = '',
  }) {
    final token = Uri.encodeComponent(tokenTemporal.trim());

    return _request(
      method: 'POST',
      path: '/joc_lector/api/professor/rebutjar_solicitud?token=$token',
      body: {
        'token': tokenTemporal.trim(),
        'action_token': tokenTemporal.trim(),
        if (motiu.trim().isNotEmpty) 'motiu': motiu.trim(),
        if (motiu.trim().isNotEmpty) 'reason': motiu.trim(),
      },
    );
  }

  Future<ProfessorInvitationActionResult> acceptarInvitacioProfessor({
    required String tokenInvitacio,
  }) async {
    final token = tokenInvitacio.trim();

    if (token.isEmpty) {
      return const ProfessorInvitationActionResult(
        status: ProfessorInvitationStatus.invalid,
        message: 'Token d’invitació no vàlid.',
      );
    }

    final response = await _rawRequest(
      method: 'POST',
      path:
          '/joc_lector/professor/invitacio?token=${Uri.encodeComponent(token)}',
      body: {'token': token},
    );

    final body = response.body.toLowerCase();

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        (body.contains('invitacio acceptada') ||
            body.contains('invitació acceptada') ||
            body.contains('already_accepted') ||
            body.contains('ja acceptada'))) {
      return const ProfessorInvitationActionResult(
        status: ProfessorInvitationStatus.accepted,
        message: 'Invitació acceptada.',
      );
    }

    if (body.contains('caducat') || body.contains('expired')) {
      return const ProfessorInvitationActionResult(
        status: ProfessorInvitationStatus.expired,
        message: 'Token invalid o caducat.',
      );
    }

    if (body.contains('invalid') || body.contains('no vàlid')) {
      return const ProfessorInvitationActionResult(
        status: ProfessorInvitationStatus.invalid,
        message: 'Token d’invitació no vàlid.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return const ProfessorInvitationActionResult(
        status: ProfessorInvitationStatus.accepted,
        message: 'Invitació processada.',
      );
    }

    return ProfessorInvitationActionResult(
      status: ProfessorInvitationStatus.invalid,
      message: 'No s’ha pogut processar la invitació.',
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> crearClasseAdmin({
    required String tokenAdmin,
    required String nomClasse,
    required String curs,
    required int nombreAlumnes,
  }) {
    final nom = nomClasse.trim();
    final cursValue = curs.trim();

    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/classe/crear',
      token: tokenAdmin,
      body: {
        ..._tokenAdminBody(tokenAdmin),
        'nom_classe': nom,
        'nom': nom,
        'class_name': nom,
        'curs': cursValue,
        'curs_grup': cursValue,
        'group': cursValue,
        'nombre_alumnes': nombreAlumnes,
        'num_alumnes': nombreAlumnes,
        'alumnes': nombreAlumnes,
      },
    );
  }

  Future<Map<String, dynamic>> configurarCentreAdmin({
    required String tokenAdmin,
    required bool rankingPublicActiu,
    bool? notifyTeacherAccessRequestEmail,
  }) {
    final body = <String, dynamic>{
      ..._tokenAdminBody(tokenAdmin),
      'ranking_public_actiu': rankingPublicActiu,
      'ranking_public': rankingPublicActiu,
      'ranquing_public_actiu': rankingPublicActiu,
      'ranquing_public': rankingPublicActiu,
      'rankingPublicActiu': rankingPublicActiu,
      'ranquingPublicActiu': rankingPublicActiu,
      'public_ranking_enabled': rankingPublicActiu,
      'publicRankingEnabled': rankingPublicActiu,
    };
    if (notifyTeacherAccessRequestEmail != null) {
      body['notify_teacher_access_request_email'] =
          notifyTeacherAccessRequestEmail;
      body['notifyTeacherAccessRequestEmail'] = notifyTeacherAccessRequestEmail;
    }
    return _request(
      method: 'POST',
      path: '/joc_lector/api/centre/admin/configuracio',
      token: tokenAdmin,
      body: body,
    );
  }

  Map<String, dynamic> _tokenAdminBody(String tokenAdmin) {
    final token = _normalizeBearerToken(tokenAdmin);

    return {
      'token': token,
      'token_admin': token,
      'admin_token': token,
      'token_admin_centre': token,
      'token_admin_center': token,
    };
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    Map<String, dynamic> body = const {},
    String token = '',
    bool allowConflictResponse = false,
  }) async {
    final base = ApiConfig.baseUrl.trim();

    if (base.isEmpty) {
      throw const ApiClientException('No s’ha pogut connectar amb Joc Lector.');
    }

    final normalizedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    final bearerToken = _normalizeBearerToken(token);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (bearerToken.isNotEmpty) 'Authorization': 'Bearer $bearerToken',
    };

    final response = method.toUpperCase() == 'GET'
        ? await _httpClient.get(uri, headers: headers)
        : await _httpClient.post(uri, headers: headers, body: jsonEncode(body));

    return _decode(response, allowConflictResponse: allowConflictResponse);
  }

  Future<http.Response> _rawRequest({
    required String method,
    required String path,
    Map<String, dynamic> body = const {},
  }) async {
    final base = ApiConfig.baseUrl.trim();

    if (base.isEmpty) {
      throw const ApiClientException('No s’ha pogut connectar amb Joc Lector.');
    }

    final normalizedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'text/html,application/json',
    };

    return method.toUpperCase() == 'GET'
        ? _httpClient.get(uri, headers: headers)
        : _httpClient.post(uri, headers: headers, body: jsonEncode(body));
  }

  Map<String, dynamic> _decode(
    http.Response response, {
    required bool allowConflictResponse,
  }) {
    final rawBody = response.body.trim();
    final decoded = rawBody.isEmpty ? <String, dynamic>{} : jsonDecode(rawBody);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (allowConflictResponse && response.statusCode == 409) {
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          map['duplicat'] = true;
          return map;
        }

        return {'duplicat': true};
      }

      final backendMessage = _extractErrorMessage(decoded, fallback: rawBody);
      final technicalMessage = RegExp(
        r'odoo|traceback|python|endpoint|exception|sql|http\s*\d+',
        caseSensitive: false,
      ).hasMatch(backendMessage);

      if (backendMessage.isNotEmpty && !technicalMessage) {
        throw ApiClientException(
          backendMessage,
          statusCode: response.statusCode,
        );
      }

      throw const ApiClientException(
        'No s’ha pogut completar l’operació. Torna-ho a provar.',
      );
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'data': decoded};
  }

  String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
  }

  String? _firstNestedString(dynamic value, List<String> keys) {
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);

      for (final key in keys) {
        final text = _readTokenScalar(map[key]).trim();

        if (text.isNotEmpty) {
          return text;
        }
      }

      for (final item in map.values) {
        final nested = _firstNestedString(item, keys);

        if (nested != null && nested.trim().isNotEmpty) {
          return nested;
        }
      }
    }

    if (value is List) {
      for (final item in value) {
        final nested = _firstNestedString(item, keys);

        if (nested != null && nested.trim().isNotEmpty) {
          return nested;
        }
      }
    }

    return null;
  }

  String _readTokenScalar(dynamic value) {
    if (value == null || value is Map || value is List) {
      return '';
    }

    return value.toString();
  }

  String _normalizeBearerToken(String token) {
    final value = token.trim();

    if (value.toLowerCase().startsWith('bearer ')) {
      return value.substring(7).trim();
    }

    return value;
  }

  Map<String, dynamic>? _readMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  String _extractErrorMessage(dynamic decoded, {required String fallback}) {
    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);

      final direct = _asCleanString(map['message']);
      if (direct != null && direct.isNotEmpty) {
        return direct;
      }

      final detail = _asCleanString(map['detail']);
      if (detail != null && detail.isNotEmpty) {
        return detail;
      }

      final error = map['error'];
      if (error is String) {
        final value = error.trim();
        if (value.isNotEmpty) {
          return value;
        }
      }

      if (error is Map) {
        final errorMap = Map<String, dynamic>.from(error);
        final nested =
            _asCleanString(errorMap['message']) ??
            _asCleanString(errorMap['detail']) ??
            _asCleanString(errorMap['error']);

        if ((nested ?? '').isNotEmpty) {
          return nested!.trim();
        }
      }

      final errors = map['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;

        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }

        if (first is Map) {
          final firstMap = Map<String, dynamic>.from(first);
          final nested =
              _asCleanString(firstMap['message']) ??
              _asCleanString(firstMap['detail']) ??
              _asCleanString(firstMap['error']);

          if ((nested ?? '').isNotEmpty) {
            return nested!.trim();
          }
        }
      }
    }

    final plain = fallback.trim();
    if (plain.isNotEmpty && !plain.startsWith('<!DOCTYPE html')) {
      return plain;
    }

    return '';
  }

  String? _asCleanString(dynamic value) {
    if (value == null) {
      return null;
    }

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
