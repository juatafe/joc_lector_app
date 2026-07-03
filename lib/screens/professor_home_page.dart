import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../services/classes_storage_service.dart';
import '../services/auth_storage_service.dart';
import '../services/docent_auth_service.dart';
import '../widgets/joc_action_card.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import 'cataleg_llibres_page.dart';
import 'estat_connexio_page.dart';
import 'professor_classes_page.dart';
import 'selector_rol_page.dart';
import 'top_lectures_page.dart';

class ProfessorHomePage extends StatefulWidget {
  const ProfessorHomePage({super.key});

  @override
  State<ProfessorHomePage> createState() => _ProfessorHomePageState();
}

class _ProfessorHomePageState extends State<ProfessorHomePage> {
  bool _carregant = true;

  @override
  void initState() {
    super.initState();
    _carregarResum();
  }

  Future<void> _carregarResum() async {
    var classes = await ClassesStorageService.carregarClasses();

    try {
      final classesServidor = await const DocentAuthService()
          .carregarClassesProfessor();
      classes = _fusionarClasses(classes, classesServidor);
      await ClassesStorageService.guardarClasses(classes);
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _carregant = false;
    });
  }

  List<ClasseLectora> _fusionarClasses(
    List<ClasseLectora> locals,
    List<ClasseLectora> servidor,
  ) {
    final resultat = [...locals];

    for (final remota in servidor) {
      final index = resultat.indexWhere((local) {
        if (remota.serverId.isNotEmpty && local.serverId == remota.serverId) {
          return true;
        }

        final mateixCodi =
            local.codi.trim().toUpperCase() == remota.codi.trim().toUpperCase();
        final mateixNomIGrup =
            _normalitzar(local.nom) == _normalitzar(remota.nom) &&
            _normalitzar(local.curs) == _normalitzar(remota.curs);

        return mateixCodi || mateixNomIGrup;
      });

      if (index == -1) {
        resultat.add(remota);
      } else {
        final local = resultat[index];
        resultat[index] = remota.copyWith(
          alumnes: local.alumnes.isNotEmpty ? local.alumnes : remota.alumnes,
          docentEmail: local.docentEmail.isNotEmpty
              ? local.docentEmail
              : remota.docentEmail,
        );
      }
    }

    return resultat;
  }

  String _normalitzar(String text) {
    const accents = {
      'À': 'A',
      'Á': 'A',
      'È': 'E',
      'É': 'E',
      'Í': 'I',
      'Ï': 'I',
      'Ò': 'O',
      'Ó': 'O',
      'Ú': 'U',
      'Ü': 'U',
      'Ç': 'C',
    };

    var resultat = text.toUpperCase();

    accents.forEach((origen, desti) {
      resultat = resultat.replaceAll(origen, desti);
    });

    return resultat.replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  Future<void> _obrirCataleg() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CatalegLlibresPage()));

    _carregarResum();
  }

  Future<void> _obrirClassesLectores() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProfessorClassesPage()));

    _carregarResum();
  }

  Future<void> _obrirTopLectures() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TopLecturesPage()));

    _carregarResum();
  }

  Future<void> _tancarSessioDocent() async {
    await AuthStorageService.eliminarSessio();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppTexts.docentSessioTancada)));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SelectorRolPage()),
      (route) => false,
    );
  }

  void _obrirEstatConnexio() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EstatConnexioPage()));
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: AppTexts.espaiDocentTitle,
      actions: [
        IconButton(
          onPressed: _carregarResum,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Actualitzar',
        ),
        IconButton(
          onPressed: _obrirEstatConnexio,
          icon: const Icon(Icons.info_outline_rounded),
          tooltip: AppTexts.estatConnexioTitle,
        ),
        IconButton(
          onPressed: _tancarSessioDocent,
          icon: const Icon(Icons.logout_rounded),
          tooltip: AppTexts.docentTancarSessio,
        ),
      ],
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 12),
                const JocHeader(
                  icon: Icons.co_present_rounded,
                  title: AppTexts.espaiDocentTitle,
                  subtitle: AppTexts.espaiDocentSubtitle,
                ),
                const SizedBox(height: 34),
                Expanded(
                  child: ListView(
                    children: [
                      JocActionCard(
                        icon: Icons.class_rounded,
                        title: AppTexts.classesLectores,
                        subtitle: AppTexts.classesLectoresSub,
                        onTap: _obrirClassesLectores,
                      ),
                      JocActionCard(
                        icon: Icons.library_books_rounded,
                        title: AppTexts.catalegTitle,
                        subtitle: AppTexts.catalegDocentSub,
                        onTap: _obrirCataleg,
                      ),
                      JocActionCard(
                        icon: Icons.leaderboard_rounded,
                        title: AppTexts.topLectures,
                        subtitle: AppTexts.topLecturesSub,
                        onTap: _obrirTopLectures,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
