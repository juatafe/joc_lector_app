import 'package:shared_preferences/shared_preferences.dart';

class AlumneContext {
  const AlumneContext({this.codiClasse = '', this.codiAcces = ''});

  final String codiClasse;
  final String codiAcces;

  bool get teContext =>
      codiClasse.trim().isNotEmpty || codiAcces.trim().isNotEmpty;
}

class AlumneContextService {
  static const _keyCodiClasse = 'joc_lector_alumne_codi_classe_actiu';
  static const _keyCodiAcces = 'joc_lector_alumne_codi_acces_actiu';

  static Future<void> guardarContext({
    required String codiClasse,
    required String codiAcces,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_keyCodiClasse, codiClasse.trim().toUpperCase());
    await prefs.setString(_keyCodiAcces, codiAcces.trim().toUpperCase());
  }

  static Future<AlumneContext> carregarContext() async {
    final prefs = await SharedPreferences.getInstance();

    return AlumneContext(
      codiClasse: prefs.getString(_keyCodiClasse) ?? '',
      codiAcces: prefs.getString(_keyCodiAcces) ?? '',
    );
  }

  static Future<void> netejarContext() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_keyCodiClasse);
    await prefs.remove(_keyCodiAcces);
  }
}
