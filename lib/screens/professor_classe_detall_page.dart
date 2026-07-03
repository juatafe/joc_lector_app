import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../services/classes_storage_service.dart';
import '../services/docent_auth_service.dart';
import '../services/llibres_storage_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_action_card.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';
import 'professor_alumnes_page.dart';
import 'professor_progres_page.dart';
import 'professor_reptes_page.dart';
import 'professor_validacions_page.dart';

class ProfessorClasseDetallPage extends StatefulWidget {
  const ProfessorClasseDetallPage({super.key, required this.classe});

  final ClasseLectora classe;

  @override
  State<ProfessorClasseDetallPage> createState() =>
      _ProfessorClasseDetallPageState();
}

class _ProfessorClasseDetallPageState extends State<ProfessorClasseDetallPage> {
  bool _carregant = true;
  bool _reenviantCredencials = false;
  ClasseLectora? _classeServidor;
  int _totalLlibres = 0;
  int _pendents = 0;
  int _validats = 0;
  int _calAmpliar = 0;
  int _noValidats = 0;
  int _totalPagines = 0;

  @override
  void initState() {
    super.initState();
    _carregarEstadistiques();
  }

  Future<void> _carregarEstadistiques() async {
    final llibres = <Llibre>[];

    for (final alumne in widget.classe.alumnes) {
      final llibresAlumne = await LlibresStorageService.carregarLlibres(
        alumne.codiAcces,
      );
      llibres.addAll(llibresAlumne);
    }

    final llibresAntics = await LlibresStorageService.carregarLlibres(
      widget.classe.codi,
    );
    llibres.addAll(llibresAntics);

    if (!mounted) return;

    setState(() {
      _totalLlibres = llibres.length;
      _pendents = llibres
          .where((l) => l.validacio == LlibreValidacio.pendent)
          .length;
      _validats = llibres
          .where((l) => l.validacio == LlibreValidacio.validat)
          .length;
      _calAmpliar = llibres
          .where((l) => l.validacio == LlibreValidacio.calAmpliar)
          .length;
      _noValidats = llibres
          .where((l) => l.validacio == LlibreValidacio.noValidat)
          .length;
      _totalPagines = llibres
          .where((l) => l.validacio == LlibreValidacio.validat)
          .fold<int>(0, (total, l) => total + l.pagines);
      _carregant = false;
    });
  }

  Future<void> _copiarCodi() async {
    await Clipboard.setData(ClipboardData(text: widget.classe.codi));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppTexts.classeCodiCopiat} ${widget.classe.codi}'),
      ),
    );
  }

  Future<void> _reenviarCredencials() async {
    final classe = await _classeAmbServerId();

    if (!mounted) return;

    if (classe.serverId.isEmpty && classe.codi.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.credencialsClasseLocal)),
      );
      return;
    }

    setState(() {
      _reenviantCredencials = true;
    });

    try {
      await const DocentAuthService().reenviarCredencialsClasse(
        codiClasse: classe.codi,
        classeId: classe.serverId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.credencialsReenviades)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _reenviantCredencials = false;
        });
      }
    }
  }

  Future<ClasseLectora> _classeAmbServerId() async {
    final actual = _classeServidor ?? widget.classe;

    if (actual.serverId.isNotEmpty) {
      return actual;
    }

    try {
      final classesServidor = await const DocentAuthService()
          .carregarClassesProfessor();
      final trobada = _trobarClasseServidor(classesServidor, widget.classe);

      if (trobada == null) {
        return actual;
      }

      final fusionada = trobada.copyWith(
        alumnes: widget.classe.alumnes.isNotEmpty
            ? widget.classe.alumnes
            : trobada.alumnes,
        docentEmail: widget.classe.docentEmail.isNotEmpty
            ? widget.classe.docentEmail
            : trobada.docentEmail,
      );

      await ClassesStorageService.actualitzarClasse(fusionada);

      if (mounted) {
        setState(() {
          _classeServidor = fusionada;
        });
      }

      return fusionada;
    } catch (_) {
      return actual;
    }
  }

  ClasseLectora? _trobarClasseServidor(
    List<ClasseLectora> classes,
    ClasseLectora local,
  ) {
    for (final classe in classes) {
      final mateixCodi =
          classe.codi.trim().toUpperCase() == local.codi.trim().toUpperCase();
      final mateixNomIGrup =
          _normalitzar(local.nom) == _normalitzar(classe.nom) &&
          _normalitzar(local.curs) == _normalitzar(classe.curs);

      if (mateixCodi || mateixNomIGrup) {
        return classe;
      }
    }

    return null;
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

  void _obrirAlumnes() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ProfessorAlumnesPage(classe: _classeServidor ?? widget.classe),
      ),
    );
  }

  Future<void> _obrirValidacions() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ProfessorValidacionsPage(codiClasseInicial: widget.classe.codi),
      ),
    );

    _carregarEstadistiques();
  }

  @override
  Widget build(BuildContext context) {
    final classe = _classeServidor ?? widget.classe;
    final tePendents = _pendents > 0;

    return JocPage(
      title: classe.nom,
      actions: [
        IconButton(
          onPressed: _carregarEstadistiques,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Actualitzar',
        ),
      ],
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const JocHeader(
                  icon: Icons.class_rounded,
                  title: '',
                  subtitle: '',
                  compact: true,
                ),
                Text(
                  classe.nom,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: JocColors.darkGreen,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  classe.curs,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 20),

                // Codi de classe
                Card(
                  color: JocColors.card,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: JocColors.green.withValues(alpha: 0.20),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: JocColors.green.withValues(alpha: 0.12),
                      ),
                      child: const Icon(
                        Icons.tag_rounded,
                        color: JocColors.green,
                      ),
                    ),
                    title: Text(
                      classe.codi,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 2,
                        color: JocColors.darkGreen,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: JocColors.green,
                      ),
                      onPressed: _copiarCodi,
                      tooltip: AppTexts.copiarCodi,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Resum de la classe
                Card(
                  color: JocColors.card,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: JocColors.green.withValues(alpha: 0.20),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              tePendents
                                  ? Icons.notification_important_rounded
                                  : Icons.check_circle_rounded,
                              color: tePendents
                                  ? JocColors.warning
                                  : JocColors.green,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Resum de la classe',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: JocColors.darkGreen,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.school_rounded,
                                title: '${classe.totalAlumnes}',
                                subtitle: AppTexts.classeAlumnat,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.menu_book_rounded,
                                title: '$_totalLlibres',
                                subtitle: 'Llibres:',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.hourglass_top_rounded,
                                title: '$_pendents',
                                subtitle: AppTexts.classeLecturesPendents,
                                color: tePendents
                                    ? JocColors.warning
                                    : JocColors.info,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.verified_rounded,
                                title: '$_validats',
                                subtitle: AppTexts.classeLecturesRevisades,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.edit_note_rounded,
                                title: '$_calAmpliar',
                                subtitle: AppTexts.passaportCalAmpliar,
                                color: _calAmpliar > 0
                                    ? JocColors.warning
                                    : JocColors.info,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: JocStatCard(
                                icon: Icons.cancel_rounded,
                                title: '$_noValidats',
                                subtitle: AppTexts.passaportNoValidats,
                                color: _noValidats > 0
                                    ? JocColors.danger
                                    : JocColors.info,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        JocStatCard(
                          icon: Icons.description_rounded,
                          title: '$_totalPagines',
                          subtitle: AppTexts.classePaginesValidades,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Accés ràpid
                Text(
                  AppTexts.classeAccesRapid,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: JocColors.darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),

                JocActionCard(
                  icon: Icons.badge_rounded,
                  title: AppTexts.classeCodisLectura,
                  subtitle: '${classe.totalAlumnes} codis individuals',
                  onTap: _obrirAlumnes,
                ),

                JocActionCard(
                  icon: _reenviantCredencials
                      ? Icons.hourglass_top_rounded
                      : Icons.mark_email_read_rounded,
                  title: AppTexts.reenviarCredencials,
                  subtitle: _reenviantCredencials
                      ? AppTexts.reenviarCredencialsEnviantSub
                      : AppTexts.reenviarCredencialsSub,
                  onTap: () {
                    if (!_reenviantCredencials) {
                      _reenviarCredencials();
                    }
                  },
                ),

                JocActionCard(
                  icon: Icons.fact_check_rounded,
                  title: AppTexts.classeLecturesRevisar,
                  subtitle: tePendents
                      ? '$_pendents ${AppTexts.classeLecturesPendentsCount}'
                      : AppTexts.classeTotAlDia,
                  badge: _pendents,
                  onTap: _obrirValidacions,
                ),

                JocActionCard(
                  icon: Icons.emoji_events_rounded,
                  title: AppTexts.classeReptesLectors,
                  subtitle: AppTexts.classeReptesLectorsSub,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ProfessorReptesPage(codiClasse: widget.classe.codi),
                      ),
                    );
                  },
                ),

                JocActionCard(
                  icon: Icons.bar_chart_rounded,
                  title: AppTexts.classeProgresLector,
                  subtitle: AppTexts.classeProgresLectorSub,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProfessorProgresPage(classe: classe),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Llistat d'alumnat
                Text(
                  AppTexts.classeAlumnatLlistat,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: JocColors.darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),

                ...classe.alumnes.map((alumne) {
                  return Card(
                    color: JocColors.card,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: JocColors.green.withValues(alpha: 0.15),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: JocColors.green,
                        foregroundColor: Colors.white,
                        child: Text(
                          alumne.ordre.toString().padLeft(2, '0'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text(
                        alumne.usuariApp,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: JocColors.darkGreen,
                        ),
                      ),
                      subtitle: Text(
                        '${alumne.etiqueta}\n${alumne.codiAcces}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          letterSpacing: 1,
                        ),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: JocColors.green,
                      ),
                      onTap: () {
                        // TODO: obrir detall d'alumne (pas 3)
                      },
                    ),
                  );
                }),

                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
