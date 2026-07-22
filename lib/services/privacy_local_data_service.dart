import 'package:shared_preferences/shared_preferences.dart';

import 'alumne_context_service.dart';
import 'odoo_backend_config_service.dart';

abstract final class PrivacyLocalDataService {
  static const _studentExactKeys = {
    'joc_lector_passaport_personal',
    'joc_lector_seguiments_llibres',
    'joc_lector_notificacions',
  };

  static const _studentKeyPrefixes = {'joc_lector_llibres_'};

  static Future<void> clearStudentSessionData() async {
    await OdooBackendConfigService.netejarSessioAlumne();
    await AlumneContextService.netejarContext();

    final preferences = await SharedPreferences.getInstance();
    final keys = preferences.getKeys().where(
      (key) =>
          _studentExactKeys.contains(key) ||
          _studentKeyPrefixes.any(key.startsWith),
    );
    for (final key in keys.toList()) {
      await preferences.remove(key);
    }
  }
}
