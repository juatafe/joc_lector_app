import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../services/classes_storage_service.dart';
import '../services/auth_storage_service.dart';
import '../services/docent_auth_service.dart';
import '../services/llibres_storage_service.dart';
import '../services/notificacions_service.dart';
import '../services/reptes_storage_service.dart';
import '../widgets/joc_action_card.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import 'cataleg_llibres_page.dart';
import 'estat_connexio_page.dart';
import 'notificacions_page.dart';
import 'professor_classes_page.dart';
import 'professor_progres_page.dart';
import 'professor_reptes_page.dart';
import 'professor_validacions_page.dart';
import 'selector_rol_page.dart';

class ProfessorHomePage extends StatefulWidget {
  const ProfessorHomePage({super.key});

  @override
  State<ProfessorHomePage> createState() => _ProfessorHomePageState();
}

class _ProfessorHomePageState extends State<ProfessorHomePage> {
  bool _carregant = true;
  List<ClasseLectora> _classes = [];

  int _lecturesPerRevisar = 0;
  int _reptesActius = 0;
  int _avisosNoLlegits = 0;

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
    } catch (_) {
      // Si no hi ha connexió, el resum local continua sent útil.
    }

    var lecturesPendents = 0;
    var reptesActius = 0;
    final avisosNoLlegits = await NotificacionsService.comptarNoLlegides();

    for (final classe in classes) {
      for (final alumne in classe.alumnes) {
        final llibres = await LlibresStorageService.carregarLlibres(
          alumne.codiAcces,
        );

        lecturesPendents += llibres
            .where((llibre) => llibre.validacio == LlibreValidacio.pendent)
            .length;
      }

      final llibresAnticsClasse = await LlibresStorageService.carregarLlibres(
        classe.codi,
      );

      lecturesPendents += llibresAnticsClasse
          .where((llibre) => llibre.validacio == LlibreValidacio.pendent)
          .length;

      final reptes = await ReptesStorageService.carregarReptesClasse(
        classe.codi,
      );

      reptesActius += reptes.where((repte) => repte.actiu).length;
    }

    if (!mounted) return;

    setState(() {
      _classes = classes;
      _lecturesPerRevisar = lecturesPendents;
      _reptesActius = reptesActius;
      _avisosNoLlegits = avisosNoLlegits;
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

  Future<void> _obrirLecturesPerRevisar() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProfessorValidacionsPage()));

    _carregarResum();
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

  Future<void> _obrirAvisos() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            NotificacionsPage(classe: _classes.isEmpty ? null : _classes.first),
      ),
    );

    _carregarResum();
  }

  Future<void> _obrirReptesLectors() async {
    if (_classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primer cal crear una classe lectora.')),
      );
      return;
    }

    if (_classes.length == 1) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProfessorReptesPage(codiClasse: _classes.first.codi),
        ),
      );

      _carregarResum();
      return;
    }

    final classeTriada = await showModalBottomSheet<ClasseLectora>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Tria una classe',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._classes.map(
                (classe) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.class_rounded),
                    title: Text(classe.nom),
                    subtitle: Text('${classe.curs} · Codi ${classe.codi}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pop(classe),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (classeTriada == null || !mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfessorReptesPage(codiClasse: classeTriada.codi),
      ),
    );

    _carregarResum();
  }

  Future<void> _obrirProgresLector() async {
    if (_classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.primerCrearClasseLectora)),
      );
      return;
    }

    if (_classes.length == 1) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProfessorProgresPage(classe: _classes.first),
        ),
      );

      _carregarResum();
      return;
    }

    final classeTriada = await showModalBottomSheet<ClasseLectora>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                AppTexts.triaClasse,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._classes.map(
                (classe) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.class_rounded),
                    title: Text(classe.nom),
                    subtitle: Text('${classe.curs} · Codi ${classe.codi}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pop(classe),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (classeTriada == null || !mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfessorProgresPage(classe: classeTriada),
      ),
    );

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
                        icon: Icons.fact_check_rounded,
                        title: AppTexts.lectures,
                        subtitle: _lecturesPerRevisar == 0
                            ? AppTexts.lecturesSensePendents
                            : '${AppTexts.lecturesAmbPendents} $_lecturesPerRevisar',
                        badge: _lecturesPerRevisar,
                        danger: _lecturesPerRevisar > 0,
                        onTap: _obrirLecturesPerRevisar,
                      ),
                      JocActionCard(
                        icon: Icons.library_books_rounded,
                        title: AppTexts.catalegTitle,
                        subtitle: AppTexts.catalegDocentSub,
                        onTap: _obrirCataleg,
                      ),
                      JocActionCard(
                        icon: Icons.emoji_events_rounded,
                        title: AppTexts.reptesLectors,
                        subtitle: _reptesActius == 0
                            ? AppTexts.reptesLectorsSub
                            : 'Reptes actius: $_reptesActius',
                        badge: _reptesActius,
                        onTap: _obrirReptesLectors,
                      ),
                      JocActionCard(
                        icon: Icons.notifications_rounded,
                        title: AppTexts.avisosTitle,
                        subtitle: _avisosNoLlegits == 0
                            ? AppTexts.avisosNoNous
                            : AppTexts.avisosNous(_avisosNoLlegits),
                        badge: _avisosNoLlegits,
                        danger: _avisosNoLlegits > 0,
                        onTap: _obrirAvisos,
                      ),
                      JocActionCard(
                        icon: Icons.bar_chart_rounded,
                        title: AppTexts.progresLector,
                        subtitle: AppTexts.progresLectorSub,
                        onTap: _obrirProgresLector,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
