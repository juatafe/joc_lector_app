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
    final byServerId = <String, ClasseLectora>{};
    for (final item in remote) {
      if (item.serverId.isNotEmpty) byServerId[item.serverId] = item;
    }
    final pending = cached.where((item) => item.pendentSincronitzacio);
    final result = <ClasseLectora>[
      ...byServerId.values,
      ...pending.where(
        (draft) =>
            draft.clientUid.isEmpty ||
            !byServerId.values.any((item) => item.clientUid == draft.clientUid),
      ),
    ];
    return result;
  }

  Future<List<ClasseLectora>> refreshTeacherClasses() => syncTeacherClasses();
}
