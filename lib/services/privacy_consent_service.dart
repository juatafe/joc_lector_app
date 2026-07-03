import 'package:shared_preferences/shared_preferences.dart';

class PrivacyConsentState {
  const PrivacyConsentState({
    required this.accepted,
    required this.version,
    required this.acceptedAt,
  });

  final bool accepted;
  final String version;
  final String acceptedAt;
}

class PrivacyConsentService {
  static const defaultPrivacyVersion = '2026-07-02';
  static const _keyPrimeraVinculacioOdoo =
      'joc_lector_privacy_accepted_primera_vinculacio_odoo';
  static const _keyPrivacyAccepted = 'joc_lector_privacy_accepted';
  static const _keyPrivacyVersion = 'joc_lector_privacy_version';
  static const _keyPrivacyAcceptedAt = 'joc_lector_privacy_accepted_at';

  static Future<PrivacyConsentState> carregar() async {
    final prefs = await SharedPreferences.getInstance();

    return PrivacyConsentState(
      accepted: prefs.getBool(_keyPrivacyAccepted) ?? false,
      version: prefs.getString(_keyPrivacyVersion) ?? defaultPrivacyVersion,
      acceptedAt: prefs.getString(_keyPrivacyAcceptedAt) ?? '',
    );
  }

  static Future<void> registrarAcceptacio({required String version}) async {
    final prefs = await SharedPreferences.getInstance();
    final versionNeta = version.trim().isEmpty
        ? defaultPrivacyVersion
        : version;

    await prefs.setBool(_keyPrivacyAccepted, true);
    await prefs.setString(_keyPrivacyVersion, versionNeta);
    await prefs.setString(
      _keyPrivacyAcceptedAt,
      DateTime.now().toIso8601String(),
    );
  }

  static Future<bool> teAcceptadaPrimeraVinculacioOdoo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPrimeraVinculacioOdoo) ?? false;
  }

  static Future<void> marcarPrimeraVinculacioOdooAcceptada({
    required String version,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await registrarAcceptacio(version: version);
    await prefs.setBool(_keyPrimeraVinculacioOdoo, true);
  }
}
