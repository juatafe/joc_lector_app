import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../services/llibres_storage_service.dart';
import '../services/delegated_student_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';
import 'teacher_student_space_page.dart';

class ProfessorProgresPage extends StatefulWidget {
  const ProfessorProgresPage({super.key, required this.classe});

  final ClasseLectora classe;

  @override
  State<ProfessorProgresPage> createState() => _ProfessorProgresPageState();
}

class _ProfessorProgresPageState extends State<ProfessorProgresPage> {
  bool _carregant = true;
  String _cerca = '';
  String _filtre = _FiltreProgres.tots;
  List<_ProgresAlumneInfo> _infos = [];

  @override
  void initState() {
    super.initState();
    _carregarProgres();
  }

  String _clauLlibre(Llibre llibre) {
    if (llibre.llibreId.trim().isNotEmpty) {
      return 'id:${llibre.llibreId.trim()}';
    }

    return [
      llibre.codiAcces,
      llibre.alumneId,
      llibre.titol.trim().toLowerCase(),
      llibre.autor.trim().toLowerCase(),
      llibre.pagines,
      llibre.dataAfegit,
      llibre.dataActualitzacio,
    ].join('|');
  }

  void _afegirSenseDuplicar(
    List<Llibre> llibres,
    Set<String> claus,
    Llibre llibre,
  ) {
    final clau = _clauLlibre(llibre);

    if (claus.add(clau)) {
      llibres.add(llibre);
    }
  }

  bool _pertanyAAlumne(Llibre llibre, AlumneClasse alumne) {
    return llibre.codiAcces == alumne.codiAcces ||
        llibre.alumneId == alumne.idLlista;
  }

  Future<void> _carregarProgres() async {
    setState(() {
      _carregant = true;
    });

    final llibresAntics = await LlibresStorageService.carregarLlibres(
      widget.classe.codi,
    );
    final infos = <_ProgresAlumneInfo>[];

    for (final alumne in widget.classe.alumnes) {
      final llibres = <Llibre>[];
      final claus = <String>{};

      final llibresAlumne = await LlibresStorageService.carregarLlibres(
        alumne.codiAcces,
      );

      for (final llibre in llibresAlumne) {
        _afegirSenseDuplicar(
          llibres,
          claus,
          llibre.copyWith(
            codiClasse: widget.classe.codi,
            alumneId: alumne.idLlista,
            alumneEtiqueta: alumne.etiqueta,
            codiAcces: alumne.codiAcces,
          ),
        );
      }

      for (final llibre in llibresAntics.where(
        (llibre) => _pertanyAAlumne(llibre, alumne),
      )) {
        _afegirSenseDuplicar(
          llibres,
          claus,
          llibre.copyWith(
            codiClasse: widget.classe.codi,
            alumneId: alumne.idLlista,
            alumneEtiqueta: alumne.etiqueta,
            codiAcces: alumne.codiAcces,
          ),
        );
      }

      infos.add(_ProgresAlumneInfo(alumne: alumne, llibres: llibres));
    }

    if (!mounted) return;

    setState(() {
      _infos = infos;
      _carregant = false;
    });
  }

  bool _coincideixCerca(_ProgresAlumneInfo info) {
    final query = _cerca.trim().toLowerCase();

    if (query.isEmpty) {
      return true;
    }

    final text = [
      info.alumne.idLlista,
      info.alumne.etiqueta,
      info.alumne.codiAcces,
    ].join(' ').toLowerCase();

    return text.contains(query);
  }

  bool _coincideixFiltre(_ProgresAlumneInfo info) {
    switch (_filtre) {
      case _FiltreProgres.ambPendents:
        return info.pendents > 0;
      case _FiltreProgres.senseLectures:
        return info.total == 0;
      case _FiltreProgres.ambRevisades:
        return info.validats > 0;
      case _FiltreProgres.calCompletar:
        return info.calAmpliar > 0;
      case _FiltreProgres.noAcceptades:
        return info.noValidats > 0;
      case _FiltreProgres.tots:
      default:
        return true;
    }
  }

  Color _colorPrincipal(_ProgresAlumneInfo info) {
    if (info.noValidats > 0) {
      return JocColors.danger;
    }

    if (info.calAmpliar > 0 || info.pendents > 0) {
      return JocColors.warning;
    }

    if (info.validats > 0) {
      return JocColors.green;
    }

    return JocColors.info;
  }

  Future<void> _obrirEspaiLector(AlumneClasse alumne) async {
    if (alumne.serverId.isEmpty) return;
    try {
      final session = await const DelegatedStudentService().open(
        alumne.serverId,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TeacherStudentSpacePage(session: session),
        ),
      );
      await _carregarProgres();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut obrir l’espai lector.')),
      );
    }
  }

  Widget _xip(String text, Color color, IconData icon) {
    return Chip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: color.withValues(alpha: 0.35)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _infos
        .where(_coincideixCerca)
        .where(_coincideixFiltre)
        .toList();
    final totalLectures = _infos.fold<int>(
      0,
      (total, info) => total + info.total,
    );
    final totalRevisades = _infos.fold<int>(
      0,
      (total, info) => total + info.validats,
    );
    final totalPendents = _infos.fold<int>(
      0,
      (total, info) => total + info.pendents,
    );
    final totalPagines = _infos.fold<int>(
      0,
      (total, info) => total + info.paginesValidades,
    );

    return JocPage(
      title: AppTexts.progresLector,
      actions: [
        IconButton(
          onPressed: _carregarProgres,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Actualitzar',
        ),
      ],
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                JocHeader(
                  icon: Icons.bar_chart_rounded,
                  title: AppTexts.progresLector,
                  subtitle: widget.classe.nom,
                  compact: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.menu_book_rounded,
                        title: '$totalLectures',
                        subtitle: AppTexts.progresLecturesRegistrades,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.verified_rounded,
                        title: '$totalRevisades',
                        subtitle: AppTexts.progresLecturesRevisades,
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
                        title: '$totalPendents',
                        subtitle: AppTexts.progresLecturesPendents,
                        color: totalPendents > 0
                            ? JocColors.warning
                            : JocColors.info,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.description_rounded,
                        title: '$totalPagines',
                        subtitle: AppTexts.progresPaginesValidades,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: AppTexts.progresBuscar,
                    hintText: AppTexts.progresBuscarHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _cerca = value;
                    });
                  },
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _FiltreProgres.totsElsFiltres.map((filtre) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_FiltreProgres.label(filtre)),
                          selected: _filtre == filtre,
                          selectedColor: JocColors.green.withValues(
                            alpha: 0.18,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _filtre = filtre;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (visibles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 28),
                    child: Center(
                      child: Text(
                        AppTexts.progresSenseResultats,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...visibles.map((info) {
                    final color = _colorPrincipal(info);

                    return Card(
                      color: JocColors.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: color.withValues(alpha: 0.24)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: color,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    info.alumne.ordre.toString().padLeft(
                                      2,
                                      '0',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${info.alumne.idLlista} · ${info.alumne.etiqueta}',
                                        style: const TextStyle(
                                          color: JocColors.darkGreen,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        info.alumne.codiAcces,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _liniaProgres(
                              AppTexts.progresLecturesRegistrades,
                              info.total,
                            ),
                            _liniaProgres(
                              AppTexts.progresLecturesRevisades,
                              info.validats,
                            ),
                            _liniaProgres(
                              AppTexts.progresLecturesPendents,
                              info.pendents,
                            ),
                            _liniaProgres(
                              AppTexts.validacioCalAmpliar,
                              info.calAmpliar,
                            ),
                            _liniaProgres(
                              AppTexts.validacioNoValidat,
                              info.noValidats,
                            ),
                            _liniaProgres(
                              AppTexts.progresPaginesValidades,
                              info.paginesValidades,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _xip(
                                  '${AppTexts.progresRegistradesCurt} ${info.total}',
                                  JocColors.info,
                                  Icons.menu_book_rounded,
                                ),
                                _xip(
                                  '${AppTexts.progresRevisadesCurt} ${info.validats}',
                                  JocColors.green,
                                  Icons.verified_rounded,
                                ),
                                if (info.pendents > 0)
                                  _xip(
                                    '${AppTexts.progresPendentsCurt} ${info.pendents}',
                                    JocColors.warning,
                                    Icons.hourglass_top_rounded,
                                  ),
                                if (info.calAmpliar > 0)
                                  _xip(
                                    '${AppTexts.validacioCalAmpliar} ${info.calAmpliar}',
                                    JocColors.warning,
                                    Icons.edit_note_rounded,
                                  ),
                                if (info.noValidats > 0)
                                  _xip(
                                    '${AppTexts.validacioNoValidat} ${info.noValidats}',
                                    JocColors.danger,
                                    Icons.cancel_rounded,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  Icons.description_rounded,
                                  size: 18,
                                  color: JocColors.green,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${info.paginesValidades} ${AppTexts.progresPaginesValidades.toLowerCase()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: JocColors.darkGreen,
                                  ),
                                ),
                                if (info.valoracioMitjana > 0) ...[
                                  const SizedBox(width: 14),
                                  Icon(
                                    Icons.star_rounded,
                                    size: 18,
                                    color: JocColors.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    info.valoracioMitjana.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: JocColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: info.alumne.serverId.isEmpty
                                    ? null
                                    : () => _obrirEspaiLector(info.alumne),
                                icon: const Icon(Icons.open_in_new_rounded),
                                label: const Text('Vore espai lector'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _LiniaProgres extends StatelessWidget {
  const _LiniaProgres({required this.label, required this.valor});

  final String label;
  final int valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$valor',
            style: const TextStyle(
              color: JocColors.darkGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _liniaProgres(String label, int valor) {
  return _LiniaProgres(label: label, valor: valor);
}

class _FiltreProgres {
  static const tots = 'tots';
  static const ambPendents = 'amb_pendents';
  static const senseLectures = 'sense_lectures';
  static const ambRevisades = 'amb_revisades';
  static const calCompletar = 'cal_completar';
  static const noAcceptades = 'no_acceptades';

  static const totsElsFiltres = [
    tots,
    ambPendents,
    senseLectures,
    ambRevisades,
    calCompletar,
    noAcceptades,
  ];

  static String label(String filtre) {
    switch (filtre) {
      case ambPendents:
        return AppTexts.progresFiltreAmbPendents;
      case senseLectures:
        return AppTexts.progresFiltreSenseLectures;
      case ambRevisades:
        return AppTexts.progresFiltreAmbRevisades;
      case calCompletar:
        return AppTexts.progresFiltreCalCompletar;
      case noAcceptades:
        return AppTexts.progresFiltreNoAcceptades;
      case tots:
      default:
        return AppTexts.progresFiltreTots;
    }
  }
}

class _ProgresAlumneInfo {
  const _ProgresAlumneInfo({required this.alumne, required this.llibres});

  final AlumneClasse alumne;
  final List<Llibre> llibres;

  int get total => llibres.length;

  int get validats => llibres
      .where((llibre) => llibre.validacio == LlibreValidacio.validat)
      .length;

  int get pendents => llibres
      .where((llibre) => llibre.validacio == LlibreValidacio.pendent)
      .length;

  int get calAmpliar => llibres
      .where((llibre) => llibre.validacio == LlibreValidacio.calAmpliar)
      .length;

  int get noValidats => llibres
      .where((llibre) => llibre.validacio == LlibreValidacio.noValidat)
      .length;

  int get paginesValidades => llibres
      .where((llibre) => llibre.validacio == LlibreValidacio.validat)
      .fold<int>(0, (total, llibre) => total + llibre.pagines);

  double get valoracioMitjana {
    final valorades = llibres
        .where(
          (llibre) =>
              llibre.validacio == LlibreValidacio.validat &&
              llibre.valoracio > 0,
        )
        .toList();

    if (valorades.isEmpty) {
      return 0;
    }

    final total = valorades.fold<int>(
      0,
      (suma, llibre) => suma + llibre.valoracio,
    );

    return total / valorades.length;
  }
}
