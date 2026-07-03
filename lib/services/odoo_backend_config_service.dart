import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/odoo_backend_state.dart';

class OdooBackendConfigService {
  static const _key = 'joc_lector_odoo_backend_state';

  static Future<OdooBackendState> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return OdooBackendState(
        baseUrl: ApiConfig.baseUrl,
        appUid: _generarAppUid(),
      );
    }

    final decoded = jsonDecode(rawData);

    if (decoded is! Map) {
      return OdooBackendState(
        baseUrl: ApiConfig.baseUrl,
        appUid: _generarAppUid(),
      );
    }

    final state = OdooBackendState.fromJson(Map<String, dynamic>.from(decoded));

    return state.copyWith(
      baseUrl: state.baseUrl.isEmpty ? ApiConfig.baseUrl : state.baseUrl,
      appUid: state.appUid.isEmpty ? _generarAppUid() : state.appUid,
    );
  }

  static Future<void> guardar(OdooBackendState state) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, jsonEncode(state.toJson()));
  }

  static Future<String> carregarAppUid() async {
    final state = await carregar();

    if (state.appUid.isNotEmpty) {
      await guardar(state);
      return state.appUid;
    }

    final actualitzat = state.copyWith(appUid: _generarAppUid());
    await guardar(actualitzat);

    return actualitzat.appUid;
  }

  static Future<void> guardarContextAlumne({
    required String token,
    required String codiClasse,
    required String centreId,
    String centreNom = '',
    String classeNom = '',
    String codiEntrada = '',
  }) async {
    final state = await carregar();

    await guardar(
      state.copyWith(
        alumneToken: token,
        codiClasseActual: codiClasse,
        centreIdActual: centreId,
        centreNomActual: centreNom,
        classeNomActual: classeNom,
        codiEntradaActual: codiEntrada,
        ultimaConnexioOk: true,
        ultimError: '',
      ),
    );
  }

  static Future<void> netejarSessioAlumne() async {
    final state = await carregar();

    await guardar(
      state.copyWith(
        alumneToken: '',
        codiClasseActual: '',
        centreIdActual: '',
        centreNomActual: '',
        classeNomActual: '',
        codiEntradaActual: '',
      ),
    );
  }

  static Future<void> marcarConnexioOk() async {
    final state = await carregar();

    await guardar(state.copyWith(ultimaConnexioOk: true, ultimError: ''));
  }

  static Future<void> marcarError(String error) async {
    final state = await carregar();

    await guardar(
      state.copyWith(ultimaConnexioOk: false, ultimError: error.trim()),
    );
  }

  static String _generarAppUid() {
    return 'app_${DateTime.now().microsecondsSinceEpoch}';
  }
}
