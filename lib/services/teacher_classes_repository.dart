import 'package:flutter/foundation.dart';

import '../models/classe_lectora.dart';
import 'auth_storage_service.dart';
import 'classes_storage_service.dart';
import 'docent_auth_service.dart';
import 'odoo_backend_config_service.dart';

typedef TeacherClassesLoader = Future<List<ClasseLectora>> Function();

class TeacherClassesRepository {
  const TeacherClassesRepository({TeacherClassesLoader? remoteLoader})
    : _remoteLoader = remoteLoader;

  final TeacherClassesLoader? _remoteLoader;

  Future<String> _identity() async {
    final session = await AuthStorageService.carregarSessio();
    final backend = await OdooBackendConfigService.carregar();
    if (session == null) return '';
    return '${backend.baseUrl}|${session.docentId ?? session.email}|${session.centreId ?? ''}';
  }

  Future<List<ClasseLectora>> getCachedTeacherClasses() async {
    final identity = await _identity();
    if (identity.isEmpty) return const [];
    return ClassesStorageService.carregarClassesDocentInstitucional(identity);
  }

  Future<List<ClasseLectora>> syncTeacherClasses() async {
    final identity = await _identity();
    if (identity.isEmpty) {
      throw StateError('No hi ha una sessió docent institucional activa.');
    }
    final cached = await getCachedTeacherClasses();
    final remote =
        await (_remoteLoader ??
            const DocentAuthService().carregarClassesProfessor)();

    final result = reconcile(cached: cached, remote: remote);
    final remoteIds = result.map((item) => item.serverId).toSet();
    final removedIds = cached
        .where((item) => !remoteIds.contains(item.serverId))
        .map(
          (item) =>
              item.serverId.isEmpty ? 'local:${item.codi}' : item.serverId,
        )
        .toList();
    debugPrint(
      '[teacher-classes] local_before=${cached.length} '
      'server_count=${result.length} '
      'server_ids=${result.map((item) => item.serverId).toList()} '
      'removed_local_ids=$removedIds',
    );
    await ClassesStorageService.guardarCacheDocentInstitucional(
      identity,
      result,
    );
    return result;
  }

  static List<ClasseLectora> reconcile({
    required List<ClasseLectora> cached,
    required List<ClasseLectora> remote,
  }) {
    // Odoo is the only source of truth for institutional teacher classes.
    // Keep the argument for diagnostics/tests, but never merge local records.
    final byServerId = <String, ClasseLectora>{};
    for (final item in remote) {
      if (item.serverId.isNotEmpty) {
        byServerId[item.serverId] = item;
      }
    }
    return List<ClasseLectora>.unmodifiable(byServerId.values);
  }

  Future<List<ClasseLectora>> refreshTeacherClasses() => syncTeacherClasses();
}
