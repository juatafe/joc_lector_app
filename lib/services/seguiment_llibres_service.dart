import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/seguiment_llibre.dart';

class SeguimentLlibresService {
  static const _key = 'joc_lector_seguiments_llibres';

  static Future<List<SeguimentLlibre>> carregarSeguiments() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_key);

    if (rawData == null) {
      return [];
    }

    final decoded = jsonDecode(rawData);
    final seguiments = <SeguimentLlibre>[];

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          seguiments.add(
            SeguimentLlibre.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return seguiments;
  }

  static Future<void> guardarSeguiments(
    List<SeguimentLlibre> seguiments,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = jsonEncode(
      seguiments.map((seguiment) => seguiment.toJson()).toList(),
    );

    await prefs.setString(_key, rawData);
  }

  static Future<bool> estaSeguit(String llibreId) async {
    final seguiments = await carregarSeguiments();

    return seguiments.any(
      (seguiment) => seguiment.llibreId == llibreId && seguiment.actiu,
    );
  }

  static Future<void> activarSeguiment(String llibreId) async {
    final seguiments = await carregarSeguiments();
    final index = seguiments.indexWhere(
      (seguiment) => seguiment.llibreId == llibreId,
    );

    final seguiment = SeguimentLlibre(
      llibreId: llibreId,
      actiu: true,
      dataAlta: DateTime.now().toIso8601String(),
    );

    if (index == -1) {
      seguiments.add(seguiment);
    } else {
      seguiments[index] = seguiments[index].copyWith(
        actiu: true,
        dataAlta: seguiments[index].dataAlta.isEmpty
            ? seguiment.dataAlta
            : seguiments[index].dataAlta,
      );
    }

    await guardarSeguiments(seguiments);
  }

  static Future<void> desactivarSeguiment(String llibreId) async {
    final seguiments = await carregarSeguiments();
    final index = seguiments.indexWhere(
      (seguiment) => seguiment.llibreId == llibreId,
    );

    if (index == -1) {
      return;
    }

    seguiments[index] = seguiments[index].copyWith(actiu: false);

    await guardarSeguiments(seguiments);
  }

  static Future<bool> alternarSeguiment(String llibreId) async {
    final seguit = await estaSeguit(llibreId);

    if (seguit) {
      await desactivarSeguiment(llibreId);
      return false;
    }

    await activarSeguiment(llibreId);
    return true;
  }
}
