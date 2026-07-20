import 'dart:async';

import '../models/centre_lector.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../models/odoo_sync.dart';
import '../models/repte_lector.dart';
import 'api_client.dart';
import 'odoo_api_service.dart';
import 'odoo_backend_config_service.dart';

class OdooSyncService {
  OdooSyncService({OdooApiService? api}) : api = api ?? OdooApiService();

  final OdooApiService api;

  Future<bool> teBackendConfigurat() async {
    final state = await OdooBackendConfigService.carregar();

    return state.baseUrl.trim().isNotEmpty;
  }

  Future<AccesAlumneOdoo?> buscarAlumnePerCodi(
    String codi, {
    String codiClasse = '',
    String nomVisible = '',
    bool? privacyAccepted,
    String? privacyVersion,
  }) async {
    if (!await teBackendConfigurat()) {
      return null;
    }

    final codiNet = codi.trim().toUpperCase();
    final codiClasseNet = codiClasse.trim().toUpperCase();

    if (codiNet.isEmpty && codiClasseNet.isEmpty) {
      return null;
    }

    final appUid = await OdooBackendConfigService.carregarAppUid();
    final acces = await api.entrarClasse(
      codiClasse: codiClasseNet.isNotEmpty ? codiClasseNet : codiNet,
      codiAlumne: codiClasseNet.isNotEmpty ? codiNet : '',
      appUid: appUid,
      nomVisible: nomVisible,
      privacyAccepted: privacyAccepted,
      privacyVersion: privacyVersion,
    );

    await OdooBackendConfigService.guardarContextAlumne(
      token: acces.token,
      codiClasse: acces.classe.codi,
      centreId: acces.centre?.id ?? acces.classe.centreId,
      centreNom: acces.centre?.nom ?? '',
      classeNom: acces.classe.nom,
      codiEntrada: codiNet,
    );

    return acces;
  }

  Future<List<Llibre>> sincronitzarLecturesAlumne({
    required String codiAcces,
    required String codiClasse,
    required String alumneId,
    required List<Llibre> lectures,
  }) async {
    if (!await teBackendConfigurat()) {
      return lectures;
    }

    final state = await OdooBackendConfigService.carregar();

    if (state.alumneToken.trim().isEmpty || state.appUid.trim().isEmpty) {
      return lectures;
    }

    final result = await api.sincronitzarLectures(
      token: state.alumneToken,
      appUid: state.appUid,
      lectures: lectures,
    );

    return fusionarLecturesSincronitzades(
      locals: lectures,
      servidor: result.lectures,
    );
  }

  Future<void> sincronitzarCentre(CentreLector centre) async {
    if (!await teBackendConfigurat()) {
      return;
    }

    // Endpoint docent pendent en Odoo. Es conserva el mètode perquè la Flutter
    // app ja el crida després de guardar el centre localment.
  }

  Future<void> sincronitzarClasses(List<ClasseLectora> classes) async {
    if (!await teBackendConfigurat()) {
      return;
    }

    // Endpoint docent pendent en Odoo.
  }

  Future<void> sincronitzarReptes(List<RepteLector> reptes) async {
    if (!await teBackendConfigurat()) {
      return;
    }

    // Endpoint docent pendent en Odoo.
  }

  Future<SnapshotDocentOdoo?> carregarSnapshotDocent() async {
    if (!await teBackendConfigurat()) {
      return null;
    }

    return null;
  }

  Future<void> demanarRecuperacioAcces({required String emailTemporal}) async {
    if (!await teBackendConfigurat()) {
      return;
    }

    // Endpoint de recuperació pendent de tancar en el contracte Odoo actual.
  }

  Future<void> silenciosament(Future<void> Function() action) async {
    if (!await teBackendConfigurat()) {
      return;
    }

    try {
      await action().timeout(const Duration(seconds: 10));
      await OdooBackendConfigService.marcarConnexioOk();
    } on TimeoutException {
      await OdooBackendConfigService.marcarError('Temps d’espera esgotat.');
      return;
    } on ApiClientException {
      await OdooBackendConfigService.marcarError(
        'No s’ha pogut connectar amb Joc Lector.',
      );
      return;
    } catch (_) {
      await OdooBackendConfigService.marcarError(
        'No s’ha pogut completar la sincronització. Torna-ho a provar.',
      );
      return;
    }
  }

  static List<Llibre> fusionarLecturesSincronitzades({
    required List<Llibre> locals,
    required List<Llibre> servidor,
  }) {
    final resultat = List<Llibre>.from(locals);

    for (final lecturaServidor in servidor) {
      final index = resultat.indexWhere(
        (local) => mateixaLectura(local, lecturaServidor),
      );

      final actualitzada = lecturaServidor.copyWith(
        syncStatus: LlibreSyncStatus.sincronitzat,
        lastSyncAt: DateTime.now().toIso8601String(),
        syncError: '',
      );

      if (index == -1) {
        resultat.add(actualitzada);
        continue;
      }

      resultat[index] = resultat[index].copyWith(
        serverId: actualitzada.serverId.isNotEmpty
            ? actualitzada.serverId
            : resultat[index].serverId,
        validacio: actualitzada.validacio,
        comentariProfessor: actualitzada.comentariProfessor.isNotEmpty
            ? actualitzada.comentariProfessor
            : resultat[index].comentariProfessor,
        syncStatus: LlibreSyncStatus.sincronitzat,
        lastSyncAt: actualitzada.lastSyncAt,
        syncError: '',
      );
    }

    return resultat;
  }

  static bool mateixaLectura(Llibre a, Llibre b) {
    if (a.clientUid.isNotEmpty && a.clientUid == b.clientUid) {
      return true;
    }

    if (a.serverId.isNotEmpty && a.serverId == b.serverId) {
      return true;
    }

    if (a.llibreId.isNotEmpty && a.llibreId == b.llibreId) {
      return true;
    }

    return a.isbn.isNotEmpty && a.isbn == b.isbn;
  }
}
