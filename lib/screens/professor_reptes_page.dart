import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../models/repte_lector.dart';
import '../services/cataleg_llibres_service.dart';
import '../services/classes_storage_service.dart';
import '../services/llibres_storage_service.dart';
import '../services/odoo_api_service.dart';
import '../services/reptes_storage_service.dart';
import '../services/challenge_scoring_rules.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';

class ProfessorReptesPage extends StatefulWidget {
  const ProfessorReptesPage({super.key, required this.codiClasse});

  final String codiClasse;

  @override
  State<ProfessorReptesPage> createState() => _ProfessorReptesPageState();
}

class _ProfessorReptesPageState extends State<ProfessorReptesPage> {
  List<RepteLector> _reptes = [];
  bool _carregant = true;

  @override
  void initState() {
    super.initState();
    _carregarReptes();
  }

  Future<void> _carregarReptes() async {
    var reptes = <RepteLector>[];
    try {
      reptes = await OdooApiService().carregarReptesProfessor(
        codiClasse: widget.codiClasse,
      );
      final locals = await ReptesStorageService.carregarReptes();
      final altres = locals
          .where((repte) => repte.codiClasse != widget.codiClasse)
          .toList();
      await ReptesStorageService.guardarReptes([...altres, ...reptes]);
    } catch (_) {
      reptes = await ReptesStorageService.carregarReptesClasse(
        widget.codiClasse,
      );
    }

    if (!mounted) return;
    setState(() {
      _reptes = reptes;
      _carregant = false;
    });
  }

  String _generarId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  Future<void> _obrirCrearRepte() async {
    final resultat = await showDialog<RepteLector>(
      context: context,
      builder: (_) => _DialogCrearRepte(
        codiClasse: widget.codiClasse,
        generarId: _generarId,
      ),
    );

    if (resultat == null) return;

    late final RepteLector repteGuardat;
    try {
      repteGuardat = await OdooApiService().guardarRepteProfessor(resultat);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No s’ha pogut guardar el repte. No s’han aplicat els canvis.',
            ),
          ),
        );
      }
      return;
    }

    await ReptesStorageService.afegirRepte(repteGuardat);
    await _carregarReptes();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Repte guardat correctament.')),
    );
  }

  Future<void> _eliminarRepte(RepteLector repte) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppTexts.eliminarRepte),
        content: Text('${AppTexts.eliminarRepteConfirm}\n\n"${repte.titol}"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppTexts.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppTexts.eliminarRepte),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await OdooApiService().eliminarRepteProfessor(repte.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    await ReptesStorageService.eliminarRepte(repte.id);
    await _carregarReptes();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppTexts.repteEliminat)));
  }

  Future<void> _canviarEstat(RepteLector repte, String status) async {
    final actualitzat = repte.copyWith(status: status, actiu: true);
    try {
      final guardat = await OdooApiService().guardarRepteProfessor(actualitzat);
      await ReptesStorageService.actualitzarRepte(guardat);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    await _carregarReptes();
  }

  Future<void> _editarRepte(RepteLector repte) async {
    final resultat = await showDialog<RepteLector>(
      context: context,
      builder: (_) => _DialogCrearRepte(
        codiClasse: widget.codiClasse,
        generarId: _generarId,
        inicial: repte,
      ),
    );
    if (resultat == null) return;
    try {
      final guardat = await OdooApiService().guardarRepteProfessor(resultat);
      await ReptesStorageService.actualitzarRepte(guardat);
      await _carregarReptes();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No s’ha pogut guardar el repte. No s’han aplicat els canvis.',
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Repte guardat correctament.')),
    );
  }

  Future<ClasseLectora?> _carregarClasse() async {
    final classes = await ClassesStorageService.carregarClasses();

    for (final classe in classes) {
      if (classe.codi == widget.codiClasse) {
        return classe;
      }
    }

    return null;
  }

  Future<void> _obrirVistaRepte(RepteLector repte) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _VistaPreviaReptePage(
          repte: repte,
          onEdit: () {
            Navigator.of(context).pop();
            _editarRepte(repte);
          },
        ),
      ),
    );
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

  void _afegirLlibreSenseDuplicar(
    List<Llibre> llibres,
    Set<String> claus,
    Llibre llibre,
  ) {
    final clau = _clauLlibre(llibre);

    if (claus.add(clau)) {
      llibres.add(llibre);
    }
  }

  Future<List<Llibre>> _carregarLlibresClasse() async {
    final llibres = <Llibre>[];
    final claus = <String>{};
    final classe = await _carregarClasse();

    if (classe != null) {
      for (final alumne in classe.alumnes) {
        final llibresAlumne = await LlibresStorageService.carregarLlibres(
          alumne.codiAcces,
        );

        for (final llibre in llibresAlumne) {
          _afegirLlibreSenseDuplicar(
            llibres,
            claus,
            llibre.copyWith(
              codiClasse: widget.codiClasse,
              alumneId: alumne.idLlista,
              alumneEtiqueta: alumne.etiqueta,
              codiAcces: alumne.codiAcces,
            ),
          );
        }
      }
    }

    final llibresAnticsClasse = await LlibresStorageService.carregarLlibres(
      widget.codiClasse,
    );

    for (final llibre in llibresAnticsClasse) {
      _afegirLlibreSenseDuplicar(llibres, claus, llibre);
    }

    return llibres;
  }

  Future<int> _calcularProgres(RepteLector repte) async {
    final llibres = await _carregarLlibresClasse();

    final validats = llibres
        .where((l) => l.validacio == LlibreValidacio.validat)
        .toList();

    switch (repte.tipus) {
      case TipusRepte.llibres:
        return validats.length;
      case TipusRepte.pagines:
        return validats.fold<int>(0, (total, l) => total + l.pagines);
      case TipusRepte.ressenyes:
        return validats.where((l) => l.ressenya.trim().isNotEmpty).length;
      case TipusRepte.periode:
        return validats.length;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: AppTexts.reptesTitle,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _obrirCrearRepte,
        backgroundColor: JocColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppTexts.crearRepte),
      ),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : _reptes.isEmpty
          ? Column(
              children: [
                const SizedBox(height: 40),
                const JocHeader(
                  icon: Icons.emoji_events_rounded,
                  title: AppTexts.reptesTitle,
                  subtitle: AppTexts.reptesBuits,
                  compact: true,
                ),
              ],
            )
          : ListView(
              children: [
                const SizedBox(height: 8),
                ..._reptes.map(
                  (repte) => _TarjaRepte(
                    repte: repte,
                    onView: () => _obrirVistaRepte(repte),
                    onEdit: () => _editarRepte(repte),
                    onStatus: (status) => _canviarEstat(repte, status),
                    onDelete: () => _eliminarRepte(repte),
                    calcularProgres: () async => repte.progres > 0
                        ? repte.progres
                        : _calcularProgres(repte),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}

class _TarjaRepte extends StatelessWidget {
  const _TarjaRepte({
    required this.repte,
    required this.onView,
    required this.onEdit,
    required this.onStatus,
    required this.onDelete,
    required this.calcularProgres,
  });

  final RepteLector repte;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final ValueChanged<String> onStatus;
  final VoidCallback onDelete;
  final Future<int> Function() calcularProgres;

  @override
  Widget build(BuildContext context) {
    final colorPrincipal = repte.actiu ? JocColors.green : JocColors.info;

    return Card(
      color: JocColors.card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colorPrincipal.withValues(alpha: repte.actiu ? 0.30 : 0.15),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onView,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorPrincipal.withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      _iconaTipus(repte.tipus),
                      color: colorPrincipal,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          repte.titol,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: repte.actiu
                                ? JocColors.darkGreen
                                : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          TipusRepte.label(repte.tipus),
                          style: TextStyle(
                            color: colorPrincipal,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(EstatRepte.label(repte.status)),
                    visualDensity: VisualDensity.compact,
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Gestionar repte',
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      } else {
                        onStatus(value);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Configurar repte'),
                      ),
                      if (repte.status != EstatRepte.publicat)
                        const PopupMenuItem(
                          value: EstatRepte.publicat,
                          child: Text('Publicar'),
                        ),
                      if (repte.status == EstatRepte.publicat)
                        const PopupMenuItem(
                          value: EstatRepte.ocult,
                          child: Text('Ocultar'),
                        ),
                      if (repte.status != EstatRepte.finalitzat)
                        const PopupMenuItem(
                          value: EstatRepte.finalitzat,
                          child: Text('Finalitzar'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                ],
              ),
              if (repte.descripcio.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  repte.descripcio,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.3),
                ),
              ],
              if (_resumAvancat(repte).isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  _resumAvancat(repte),
                  style: const TextStyle(
                    color: JocColors.darkGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Bonificació del repte · ${_puntuacio(repte).lines.join(' · ')} · '
                'Bonificació màxima: ${_puntuacio(repte).maximumPoints} punts'
                '${repte.tipus == TipusRepte.colleccio ? ' · Total possible: ${repte.objectiu * ChallengeScoringRules.readingPoints + _puntuacio(repte).maximumPoints} punts' : ''}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              if (repte.tipus == TipusRepte.bingo)
                Text(
                  '${repte.bingoCaselles.length} caselles configurades · '
                  'Graella: ${repte.bingoRows} × ${repte.bingoColumns}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: JocColors.darkGreen,
                  ),
                )
              else
                FutureBuilder<int>(
                  future: calcularProgres(),
                  builder: (context, snapshot) {
                    final actual = snapshot.data ?? 0;
                    final objectiu = repte.objectiu;
                    final percentatge = objectiu > 0
                        ? (actual / objectiu).clamp(0.0, 1.0)
                        : 0.0;
                    final completat = actual >= objectiu && objectiu > 0;
                    final esAvancat = TipusRepte.esAvancat(repte.tipus);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              completat
                                  ? Icons.check_circle_rounded
                                  : Icons.trending_up_rounded,
                              color: completat
                                  ? JocColors.green
                                  : JocColors.info,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              completat
                                  ? '${AppTexts.completat} $actual/$objectiu ${TipusRepte.labelObjectiu(repte.tipus)}'
                                  : '$actual/$objectiu ${TipusRepte.labelObjectiu(repte.tipus)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: completat
                                    ? JocColors.green
                                    : JocColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                        if (esAvancat) ...[
                          const SizedBox(height: 6),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            label: const Text(
                              'Configurar repte',
                              style: TextStyle(fontSize: 12),
                            ),
                            avatar: const Icon(
                              Icons.construction_rounded,
                              size: 16,
                            ),
                            backgroundColor: JocColors.warning.withValues(
                              alpha: 0.12,
                            ),
                            side: BorderSide(
                              color: JocColors.warning.withValues(alpha: 0.35),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: percentatge.toDouble(),
                            minHeight: 8,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              completat ? JocColors.green : JocColors.yellow,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      repte.dataFi.isEmpty
                          ? 'Sense data límit'
                          : 'Data límit: ${repte.dataFi}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconaTipus(String tipus) {
    switch (tipus) {
      case TipusRepte.llibres:
        return Icons.menu_book_rounded;
      case TipusRepte.pagines:
        return Icons.description_rounded;
      case TipusRepte.ressenyes:
        return Icons.rate_review_rounded;
      case TipusRepte.periode:
        return Icons.calendar_month_rounded;
      case TipusRepte.colleccio:
        return Icons.collections_bookmark_rounded;
      case TipusRepte.lecturesConcretes:
        return Icons.bookmarks_rounded;
      case TipusRepte.atrapaBandera:
        return Icons.flag_rounded;
      case TipusRepte.enigma:
        return Icons.psychology_alt_rounded;
      case TipusRepte.bingo:
        return Icons.grid_view_rounded;
      case TipusRepte.personalitzat:
        return Icons.extension_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  String _resumAvancat(RepteLector repte) {
    switch (repte.tipus) {
      case TipusRepte.atrapaBandera:
        return '${repte.fites.length} ${AppTexts.repteResumFites.toLowerCase()}';
      case TipusRepte.bingo:
        return '${AppTexts.repteCartoBingo}: ${repte.bingoCaselles.length} '
            '${AppTexts.repteResumCaselles.toLowerCase()}';
      case TipusRepte.enigma:
        return '1 ${TipusRepte.label(TipusRepte.enigma).toLowerCase()}';
      case TipusRepte.colleccio:
        final categories = repte.etiquetesObjectiu.length;
        final total = categories * repte.readingsPerCategory;
        return '$categories ${categories == 1 ? 'categoria' : 'categories'} · '
            '${repte.readingsPerCategory} '
            '${repte.readingsPerCategory == 1 ? 'lectura' : 'lectures'} per categoria · '
            '$total lectures necessàries';
      case TipusRepte.lecturesConcretes:
        return repte.etiquetesObjectiu.join(', ');
      default:
        return '';
    }
  }

  ChallengeScorePreview _puntuacio(RepteLector repte) {
    final items = repte.tipus == TipusRepte.atrapaBandera
        ? repte.fites.length
        : repte.objectiu;
    return ChallengeScoringRules.preview(
      type: repte.tipus,
      requiredItems: items,
    );
  }
}

class _VistaPreviaReptePage extends StatelessWidget {
  const _VistaPreviaReptePage({required this.repte, required this.onEdit});

  final RepteLector repte;
  final VoidCallback onEdit;

  String _dataLlegible(String value) {
    final data = DateTime.tryParse(value);
    if (data == null) return value;
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  List<Widget> _contingutEspecific(BuildContext context) {
    final puntuacio = ChallengeScoringRules.preview(
      type: repte.tipus,
      requiredItems: repte.tipus == TipusRepte.atrapaBandera
          ? repte.fites.length
          : repte.objectiu,
    );
    final bonificacio = <Widget>[
      const SizedBox(height: 16),
      Text('Bonificació', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      ...puntuacio.lines.map((line) => Text('• $line')),
      Text('• Bonificació màxima del repte: ${puntuacio.maximumPoints} punts'),
      if (repte.tipus == TipusRepte.colleccio)
        Text(
          '• Puntuació total possible: '
          '${repte.objectiu * ChallengeScoringRules.readingPoints + puntuacio.maximumPoints} punts',
        ),
      const SizedBox(height: 8),
      const Text('Cada lectura validada suma també 2 punts lectors.'),
    ];

    switch (repte.tipus) {
      case TipusRepte.colleccio:
        final categories = repte.etiquetesObjectiu;
        final total = categories.length * repte.readingsPerCategory;
        return [
          Text('Categories', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          if (categories.isEmpty)
            const Text('No hi ha categories configurades.')
          else
            ...categories.map((categoria) => Text('• $categoria')),
          const SizedBox(height: 10),
          Text(
            '${repte.readingsPerCategory} '
            '${repte.readingsPerCategory == 1 ? 'lectura' : 'lectures'} per categoria',
          ),
          Text(
            'Total mínim: $total '
            '${total == 1 ? 'lectura validada' : 'lectures validades'}',
          ),
          ...bonificacio,
          const SizedBox(height: 12),
        ];
      case TipusRepte.llibres:
      case TipusRepte.pagines:
      case TipusRepte.ressenyes:
      case TipusRepte.periode:
      case TipusRepte.lecturesConcretes:
      case TipusRepte.atrapaBandera:
      case TipusRepte.enigma:
      case TipusRepte.personalitzat:
        return [
          Text(
            'Objectiu: ${repte.objectiu} ${TipusRepte.labelObjectiu(repte.tipus)}',
          ),
          ...bonificacio,
          const SizedBox(height: 12),
        ];
      default:
        debugPrint('Tipus de repte desconegut: ${repte.tipus}');
        return const [
          Text(
            'No s’ha pogut carregar la configuració específica d’este repte.',
          ),
          SizedBox(height: 12),
        ];
    }
  }

  String _textCasella(BingoCasellaRepte cell) {
    final value = cell.valorCondicio.trim();
    switch (cell.tipusCondicio) {
      case 'book':
        if (cell.llibres.isEmpty) return 'Llibre concret';
        final book = cell.llibres.first;
        return [book.titol, if (book.autor.isNotEmpty) book.autor].join('\n');
      case 'genre':
        return 'Llig un llibre de gènere ${value.toLowerCase()}.';
      case 'language':
        final language =
            const {
              'val': 'valencià',
              'ca': 'català',
              'es': 'castellà',
              'en': 'anglés',
              'fr': 'francés',
              'other': 'un altre idioma',
            }[value] ??
            value;
        return 'Llig un llibre en $language.';
      case 'min_pages':
        return 'Llig un llibre de $value pàgines o més.';
      case 'comic':
        return 'Llig un còmic.';
      case 'poetry':
        return 'Llig un llibre de poesia.';
      case 'author':
        final article =
            RegExp(r'^[aeiouàèéíïòóúü]', caseSensitive: false).hasMatch(value)
            ? 'd’'
            : 'de ';
        return 'Llig un llibre $article$value.';
      case 'recommendation':
        return const {
              'teacher':
                  'Llig un llibre recomanat per un professor o professora.',
              'classmate':
                  'Llig un llibre recomanat per un company o companya.',
              'centre': 'Llig un llibre recomanat pel centre o la biblioteca.',
              'any': 'Llig un llibre que t’hagen recomanat.',
            }[value] ??
            'Llig un llibre que t’hagen recomanat.';
      default:
        return value.isEmpty ? cell.descripcio : value;
    }
  }

  Future<void> _obrirPdf(BuildContext context) async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Preparant el cartó…')));
    try {
      final uri = await OdooApiService().uriPdfRepteProfessor(repte.id);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('launch failed');
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut generar el PDF.')),
      );
    }
  }

  Future<void> _enviarEmail(BuildContext context) async {
    final controller = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enviar per correu'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Adreça de correu',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel·lar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || !email.contains('@')) return;
    try {
      await OdooApiService().enviarPdfRepteProfessor(
        repteId: repte.id,
        email: email,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cartó enviat correctament.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut enviar el correu.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = repte.status != EstatRepte.publicat;
    return ResponsiveScaffold(
      appBar: AppBar(
        title: const Text('Vore repte'),
        actions: [
          IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_rounded)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (preview)
            const Card(
              child: ListTile(
                leading: Icon(Icons.visibility_rounded),
                title: Text(
                  'Vista prèvia · Este repte encara no està publicat',
                ),
              ),
            ),
          Text(repte.titol, style: Theme.of(context).textTheme.headlineMedium),
          if (repte.descripcio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(repte.descripcio),
          ],
          const SizedBox(height: 12),
          Text('Estat: ${EstatRepte.label(repte.status)}'),
          const SizedBox(height: 20),
          if (repte.tipus == TipusRepte.bingo) ...[
            Text(
              '${repte.bingoRows} × ${repte.bingoColumns} · '
              '${repte.bingoCaselles.length} caselles configurades',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final visualColumns = constraints.maxWidth < 600
                    ? 2
                    : repte.bingoColumns.clamp(2, 6);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: repte.bingoCaselles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: visualColumns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final cell = repte.bingoCaselles[index];
                    final posicio = repte.bingoPosicio(index);
                    final estat = cell.completada ? 'completada' : 'pendent';
                    return Semantics(
                      button: true,
                      label:
                          'Fila ${posicio.fila}, columna ${posicio.columna}. '
                          '${_textCasella(cell)}. Estat $estat.',
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(posicio.titol),
                                  Text(
                                    posicio.resum,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              content: Text(_textCasella(cell)),
                            ),
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    posicio.etiqueta,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Expanded(
                                    child: Text(
                                      _textCasella(cell),
                                      maxLines: 6,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            if (repte.bingoLineEnabled)
              Text(
                'Recompensa per línia: ${repte.bingoLinePoints} punts lectors',
              ),
            if (repte.bingoFullEnabled)
              Text(
                'Recompensa pel cartó: ${repte.bingoFullPoints} punts lectors',
              ),
            const Text('Màxim: 126 punts'),
          ] else
            ..._contingutEspecific(context),
          if (repte.dataInici.isNotEmpty)
            Text('Data d’inici: ${_dataLlegible(repte.dataInici)}'),
          if (repte.dataFi.isNotEmpty)
            Text('Data límit: ${_dataLlegible(repte.dataFi)}'),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Editar'),
              ),
              if (repte.tipus == TipusRepte.bingo) ...[
                OutlinedButton.icon(
                  onPressed: () => _obrirPdf(context),
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Vore PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _enviarEmail(context),
                  icon: const Icon(Icons.email_rounded),
                  label: const Text('Enviar per correu'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DialogCrearRepte extends StatefulWidget {
  const _DialogCrearRepte({
    required this.codiClasse,
    required this.generarId,
    this.inicial,
  });

  final String codiClasse;
  final String Function() generarId;
  final RepteLector? inicial;

  @override
  State<_DialogCrearRepte> createState() => _DialogCrearRepteState();
}

class _DialogCrearRepteState extends State<_DialogCrearRepte> {
  final _formKey = GlobalKey<FormState>();
  final _titolController = TextEditingController();
  final _descripcioController = TextEditingController();
  final _objectiuController = TextEditingController(text: '3');
  final _etiquetesController = TextEditingController();
  final _altraCategoriaController = TextEditingController();
  final _llibresObjectiuController = TextEditingController();
  final _preguntaEnigmaController = TextEditingController();
  final _respostaEnigmaController = TextEditingController();
  final _justificacioEnigmaController = TextEditingController();
  final _casellesBingoController = TextEditingController();
  final _criteriPersonalitzatController = TextEditingController();
  final _accioPersonalitzadaController = TextEditingController();
  final _evidenciaPersonalitzadaController = TextEditingController();

  int _pasActual = 0;
  String _tipusSeleccionat = TipusRepte.llibres;
  DateTime? _dataInici;
  DateTime? _dataFi;
  String _modeBingo = ModeCompletatRepte.linia;
  int _bingoRows = 3;
  int _bingoColumns = 3;
  bool _bingoLineEnabled = true;
  bool _bingoFullEnabled = true;
  bool _bingoLineRows = true;
  bool _bingoLineColumns = true;
  bool _bingoLineDiagonals = true;
  String _bingoLineAwardMode = 'all';
  String _bingoFullAwardMode = 'all';
  String _bingoLineScope = 'class';
  String _bingoFullScope = 'class';
  final _bingoLinePointsController = TextEditingController();
  final _bingoFullPointsController = TextEditingController();
  final _wizardScrollController = ScrollController();
  final Map<int, String> _bingoErrors = {};
  String _condicioPeriode = ModeCompletatRepte.periodeLecturaRevisada;
  String _modeColleccio = ModeCompletatRepte.totes;
  int _lecturesPerCategoria = 1;
  String _modeLecturesConcretes = ModeCompletatRepte.totes;
  final List<_FitaDraft> _fitesGimcana = [_FitaDraft()];
  final List<TextEditingController> _bingoControllers = [];
  final List<List<LlibreCataleg>> _bingoLlibres = [];
  final List<String> _bingoTipus = [];
  final List<LlibreCataleg> _llibresObjectiu = [];

  @override
  void dispose() {
    _titolController.dispose();
    _descripcioController.dispose();
    _objectiuController.dispose();
    _etiquetesController.dispose();
    _altraCategoriaController.dispose();
    _llibresObjectiuController.dispose();
    _preguntaEnigmaController.dispose();
    _respostaEnigmaController.dispose();
    _justificacioEnigmaController.dispose();
    _casellesBingoController.dispose();
    _criteriPersonalitzatController.dispose();
    _accioPersonalitzadaController.dispose();
    _evidenciaPersonalitzadaController.dispose();
    _bingoLinePointsController.dispose();
    _bingoFullPointsController.dispose();
    _wizardScrollController.dispose();
    for (final fita in _fitesGimcana) {
      fita.dispose();
    }
    for (final controller in _bingoControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    if (inicial == null) {
      _prepararBingo();
      return;
    }
    _titolController.text = inicial.titol;
    _descripcioController.text = inicial.descripcio;
    _objectiuController.text = inicial.objectiu.toString();
    _etiquetesController.text = inicial.etiquetesObjectiu.join(', ');
    _lecturesPerCategoria = inicial.readingsPerCategory;
    _tipusSeleccionat = inicial.tipus;
    _dataInici = DateTime.tryParse(inicial.dataInici);
    _dataFi = DateTime.tryParse(inicial.dataFi);
    _bingoRows = inicial.bingoRows;
    _bingoColumns = inicial.bingoColumns;
    _bingoLineEnabled = inicial.bingoLineEnabled;
    _bingoFullEnabled = inicial.bingoFullEnabled;
    _bingoLineRows = inicial.bingoLineRows;
    _bingoLineColumns = inicial.bingoLineColumns;
    _bingoLineDiagonals = inicial.bingoLineDiagonals;
    _bingoLineAwardMode = inicial.bingoLineAwardMode;
    _bingoFullAwardMode = inicial.bingoFullAwardMode;
    _bingoLineScope = inicial.bingoLineScope;
    _bingoFullScope = inicial.bingoFullScope;
    _bingoLinePointsController.text = inicial.bingoLinePoints > 0
        ? inicial.bingoLinePoints.toString()
        : '';
    _bingoFullPointsController.text = inicial.bingoFullPoints > 0
        ? inicial.bingoFullPoints.toString()
        : '';
    _llibresObjectiu.addAll(
      inicial.llibresObjectiu.map(
        (llibre) => LlibreCataleg(
          id: llibre.id,
          titol: llibre.titol,
          autor: llibre.autor,
          isbn: llibre.isbn,
          pagines: 0,
        ),
      ),
    );
    if (inicial.bingoCaselles.isEmpty) {
      _prepararBingo();
    } else {
      for (final casella in inicial.bingoCaselles) {
        _bingoControllers.add(
          TextEditingController(
            text: casella.valorCondicio.isNotEmpty
                ? casella.valorCondicio
                : casella.descripcio,
          ),
        );
        _bingoLlibres.add(
          casella.llibres
              .map(
                (llibre) => LlibreCataleg(
                  id: llibre.id,
                  titol: llibre.titol,
                  autor: llibre.autor,
                  isbn: llibre.isbn,
                  pagines: 0,
                ),
              )
              .toList(),
        );
        _bingoTipus.add(casella.tipusCondicio);
      }
    }
  }

  void _canviarTipus(String tipus) {
    setState(() {
      _tipusSeleccionat = tipus;
      _etiquetesController.clear();
      _llibresObjectiuController.clear();
      _llibresObjectiu.clear();
      _preguntaEnigmaController.clear();
      _respostaEnigmaController.clear();
      _justificacioEnigmaController.clear();
      _casellesBingoController.clear();
      _criteriPersonalitzatController.clear();
      _accioPersonalitzadaController.clear();
      _evidenciaPersonalitzadaController.clear();
      for (final fita in _fitesGimcana) {
        fita.dispose();
      }
      _fitesGimcana
        ..clear()
        ..add(_FitaDraft());
      _modeBingo = ModeCompletatRepte.linia;
      _condicioPeriode = ModeCompletatRepte.periodeLecturaRevisada;
      _modeColleccio = ModeCompletatRepte.totes;
      _lecturesPerCategoria = 1;
      _modeLecturesConcretes = ModeCompletatRepte.totes;
      _prepararBingo();

      if (tipus == TipusRepte.periode || tipus == TipusRepte.enigma) {
        _objectiuController.text = '1';
      } else if (tipus == TipusRepte.atrapaBandera) {
        _objectiuController.text = '3';
      } else if (tipus == TipusRepte.bingo) {
        _objectiuController.text = '9';
      } else {
        _objectiuController.text = '3';
      }
    });
  }

  List<String> _separarValors(String text) {
    final resultat = <String>[];
    final claus = <String>{};
    for (final raw in text.split(',')) {
      final valor = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
      final clau = valor.toLowerCase();
      if (valor.isNotEmpty && claus.add(clau)) resultat.add(valor);
    }
    return resultat;
  }

  static const _categoriesHabituals = [
    'Còmic',
    'Autora',
    'Valencià',
    'Poesia',
    'Misteri',
    'Clàssic',
    'Biografia',
    'Ciència-ficció',
    'Aventura',
    'Teatre',
  ];

  void _actualitzarCategories(Iterable<String> categories) {
    _etiquetesController.text = _separarValors(
      categories.join(', '),
    ).join(', ');
  }

  void _alternarCategoria(String categoria, bool seleccionada) {
    final categories = _separarValors(_etiquetesController.text);
    categories.removeWhere(
      (item) => item.toLowerCase() == categoria.toLowerCase(),
    );
    if (seleccionada) categories.add(categoria);
    setState(() => _actualitzarCategories(categories));
  }

  void _afegirAltraCategoria() {
    final categoria = _altraCategoriaController.text.trim();
    if (categoria.isEmpty) return;
    setState(() {
      _actualitzarCategories([
        ..._separarValors(_etiquetesController.text),
        categoria,
      ]);
      _altraCategoriaController.clear();
    });
  }

  void _prepararBingo() {
    if (_bingoControllers.isNotEmpty) {
      return;
    }

    const casellesInicials = [
      'Un còmic',
      'Una autora',
      'Un llibre en valencià',
      'Un misteri',
      'Una poesia',
      'Un llibre curt',
      'Un clàssic',
      'Un llibre recomanat',
      'Un llibre de biblioteca',
    ];

    for (final text in casellesInicials) {
      _bingoControllers.add(TextEditingController(text: text));
      _bingoLlibres.add([]);
      _bingoTipus.add('free');
    }

    _casellesBingoController.text = casellesInicials.join(', ');
  }

  Future<void> _canviarMidaBingo(int rows, int columns) async {
    final total = rows * columns;
    if (total < _bingoControllers.length) {
      if ((widget.inicial?.participationCount ?? 0) > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "No es pot reduir: este bingo ja té progrés de l'alumnat.",
            ),
          ),
        );
        return;
      }
      final configured = _bingoControllers
          .skip(total)
          .where((c) => c.text.trim().isNotEmpty)
          .length;
      final accept = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reduir el cartó?'),
          content: Text(
            'La nova mida eliminarà ${_bingoControllers.length - total} caselles. '
            '$configured estan configurades. No hi ha progrés registrat.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel·lar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (accept != true) return;
    }
    setState(() {
      while (_bingoControllers.length > total) {
        _bingoControllers.removeLast().dispose();
        _bingoLlibres.removeLast();
        _bingoTipus.removeLast();
      }
      while (_bingoControllers.length < total) {
        _bingoControllers.add(TextEditingController());
        _bingoLlibres.add([]);
        _bingoTipus.add('free');
      }
      _bingoRows = rows;
      _bingoColumns = columns;
      _objectiuController.text = '$total';
    });
  }

  LlibreRepte _llibreRepte(LlibreCataleg llibre) {
    return LlibreRepte(
      id: llibre.id,
      titol: llibre.titol,
      autor: llibre.autor,
      isbn: llibre.isbn,
    );
  }

  Future<void> _seleccionarLlibresObjectiu() async {
    final seleccionats = await _obrirSelectorLlibres(_llibresObjectiu);
    if (seleccionats == null) return;

    setState(() {
      _llibresObjectiu
        ..clear()
        ..addAll(seleccionats);
      _llibresObjectiuController.text = seleccionats
          .map((llibre) => llibre.titol)
          .join(', ');
      if (_tipusSeleccionat == TipusRepte.lecturesConcretes &&
          seleccionats.isNotEmpty) {
        _objectiuController.text = seleccionats.length.toString();
      }
    });
  }

  Future<void> _seleccionarLlibresCasella(int index) async {
    final seleccionats = await _obrirSelectorLlibres(_bingoLlibres[index]);
    if (seleccionats == null) return;

    setState(() {
      _bingoLlibres[index] = seleccionats.isEmpty ? [] : [seleccionats.last];
      if (_bingoControllers[index].text.trim().isEmpty &&
          seleccionats.isNotEmpty) {
        _bingoControllers[index].text = seleccionats.last.titol;
      }
    });
  }

  Future<List<LlibreCataleg>?> _obrirSelectorLlibres(
    List<LlibreCataleg> seleccionInicial,
  ) {
    return showDialog<List<LlibreCataleg>>(
      context: context,
      builder: (_) =>
          _DialogSelectorLlibresCataleg(seleccionInicial: seleccionInicial),
    );
  }

  bool get _mostraObjectiu {
    return _tipusSeleccionat != TipusRepte.periode &&
        _tipusSeleccionat != TipusRepte.colleccio &&
        _tipusSeleccionat != TipusRepte.enigma &&
        _tipusSeleccionat != TipusRepte.atrapaBandera &&
        _tipusSeleccionat != TipusRepte.bingo;
  }

  String get _labelObjectiu {
    switch (_tipusSeleccionat) {
      case TipusRepte.llibres:
        return AppTexts.repteNombreLlibres;
      case TipusRepte.pagines:
        return AppTexts.repteNombrePagines;
      case TipusRepte.ressenyes:
        return AppTexts.repteNombreRessenyes;
      case TipusRepte.colleccio:
        return AppTexts.repteNombreMinimLectures;
      case TipusRepte.lecturesConcretes:
        return AppTexts.repteNombreLecturesNecessaries;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteNombreFites;
      case TipusRepte.bingo:
        return AppTexts.repteNombreCaselles;
      case TipusRepte.personalitzat:
        return AppTexts.repteObjectiuNumeric;
      default:
        return AppTexts.objectiuRepte;
    }
  }

  String get _ajudaObjectiu {
    switch (_tipusSeleccionat) {
      case TipusRepte.llibres:
        return AppTexts.repteAjudaLlibres;
      case TipusRepte.pagines:
        return AppTexts.repteAjudaPagines;
      case TipusRepte.ressenyes:
        return AppTexts.repteAjudaRessenyes;
      case TipusRepte.periode:
        return AppTexts.reptePeriodeAjuda;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteAjudaFites;
      case TipusRepte.lecturesConcretes:
        return AppTexts.repteSeleccioCatalegPendent;
      case TipusRepte.bingo:
        return AppTexts.repteBingoPendent;
      case TipusRepte.personalitzat:
        return AppTexts.repteAjudaPersonalitzat;
      default:
        return '';
    }
  }

  List<FitaRepte> _crearFites(int objectiu) {
    switch (_tipusSeleccionat) {
      case TipusRepte.enigma:
        return [
          FitaRepte(
            id: '${widget.generarId()}_enigma',
            titol: TipusRepte.label(TipusRepte.enigma),
            descripcio: _preguntaEnigmaController.text.trim(),
            tipus: TipusRepte.enigma,
            criteri: [
              _respostaEnigmaController.text.trim(),
              _justificacioEnigmaController.text.trim(),
            ].where((text) => text.isNotEmpty).join(' · '),
            objectiu: 1,
            requereixRevisioDocent: true,
          ),
        ];
      case TipusRepte.atrapaBandera:
        final drafts = _fitesGimcana
            .where(
              (fita) =>
                  fita.titol.text.trim().isNotEmpty ||
                  fita.descripcio.text.trim().isNotEmpty ||
                  fita.evidencia.text.trim().isNotEmpty,
            )
            .toList();
        if (drafts.isEmpty) {
          return [
            FitaRepte(
              id: '${widget.generarId()}_fita_0',
              titol: '${AppTexts.repteFita} 1',
              tipus: TipusRepte.atrapaBandera,
              objectiu: 1,
              requereixRevisioDocent: true,
            ),
          ];
        }

        return List.generate(drafts.length, (index) {
          final fita = drafts[index];
          return FitaRepte(
            id: '${widget.generarId()}_fita_$index',
            titol: fita.titol.text.trim().isEmpty
                ? '${AppTexts.repteFita} ${index + 1}'
                : fita.titol.text.trim(),
            descripcio: fita.descripcio.text.trim(),
            tipus: TipusRepte.atrapaBandera,
            criteri: fita.evidencia.text.trim(),
            objectiu: 1,
            requereixRevisioDocent: true,
          );
        });
      case TipusRepte.bingo:
        final caselles = _bingoControllers
            .map((controller) => controller.text.trim())
            .where((text) => text.isNotEmpty)
            .toList();
        return List.generate(
          caselles.length,
          (index) => FitaRepte(
            id: '${widget.generarId()}_bingo_$index',
            titol: caselles[index],
            tipus: TipusRepte.bingo,
            criteri: caselles[index],
            objectiu: 1,
            requereixRevisioDocent: true,
          ),
        );
      case TipusRepte.personalitzat:
        final accio = _accioPersonalitzadaController.text.trim();
        final evidencia = _evidenciaPersonalitzadaController.text.trim();
        final criteri = _criteriPersonalitzatController.text.trim();
        if (accio.isEmpty && evidencia.isEmpty && criteri.isEmpty) {
          return [];
        }
        return [
          FitaRepte(
            id: '${widget.generarId()}_personalitzat',
            titol: AppTexts.repteCriteriPersonalitzat,
            descripcio: [
              accio,
              evidencia,
            ].where((text) => text.isNotEmpty).join(' · '),
            tipus: TipusRepte.personalitzat,
            criteri: criteri,
            objectiu: objectiu,
            requereixRevisioDocent: true,
          ),
        ];
      default:
        return [];
    }
  }

  Future<void> _triarData(bool esInici) async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );

    if (data != null) {
      setState(() {
        if (esInici) {
          _dataInici = data;
        } else {
          _dataFi = data;
        }
      });
    }
  }

  String _formatData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '${data.year}-$mes-$dia';
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    if (_tipusSeleccionat == TipusRepte.colleccio &&
        _separarValors(_etiquetesController.text).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona almenys una categoria.')),
      );
      return;
    }
    final bingoError = _validarBingo();
    if (bingoError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(bingoError)));
      return;
    }

    final objectiu = _tipusSeleccionat == TipusRepte.atrapaBandera
        ? _fitesGimcana.length
        : _tipusSeleccionat == TipusRepte.bingo
        ? _bingoControllers.length
        : _tipusSeleccionat == TipusRepte.lecturesConcretes &&
              _llibresObjectiu.isNotEmpty
        ? _llibresObjectiu.length
        : _tipusSeleccionat == TipusRepte.colleccio
        ? _separarValors(_etiquetesController.text).length *
              _lecturesPerCategoria
        : _tipusSeleccionat == TipusRepte.personalitzat &&
              _objectiuController.text.trim().isEmpty
        ? 1
        : _mostraObjectiu
        ? int.tryParse(_objectiuController.text.trim())
        : 1;
    if (objectiu == null || objectiu <= 0) return;

    final etiquetesObjectiu = switch (_tipusSeleccionat) {
      TipusRepte.colleccio => _separarValors(_etiquetesController.text),
      TipusRepte.lecturesConcretes =>
        _llibresObjectiu.isNotEmpty
            ? _llibresObjectiu.map((llibre) => llibre.titol).toList()
            : _separarValors(_llibresObjectiuController.text),
      TipusRepte.bingo =>
        _bingoControllers
            .map((controller) => controller.text.trim())
            .where((text) => text.isNotEmpty)
            .toList(),
      _ => <String>[],
    };

    final repte = RepteLector(
      id: widget.inicial?.id ?? widget.generarId(),
      titol: _titolController.text.trim(),
      descripcio: _descripcioFinalRepte,
      tipus: _tipusSeleccionat,
      objectiu: objectiu,
      codiClasse: widget.codiClasse,
      dataInici: _dataInici != null ? _formatData(_dataInici!) : '',
      dataFi: _dataFi != null ? _formatData(_dataFi!) : '',
      dataCreacio: DateTime.now().toIso8601String(),
      fites: _crearFites(objectiu),
      etiquetesObjectiu: etiquetesObjectiu,
      readingsPerCategory: _lecturesPerCategoria,
      llibresObjectiuIds: _llibresObjectiu.map((llibre) => llibre.id).toList(),
      llibresObjectiu: _llibresObjectiu.map(_llibreRepte).toList(),
      bingoCaselles: _crearCasellesBingo(),
      modeCompletat: _modeCompletatSeleccionat,
      punts: _scorePreview.completionBonus,
      status: widget.inicial?.status ?? EstatRepte.esborrany,
      publishedAt: widget.inicial?.publishedAt ?? '',
      finishedAt: widget.inicial?.finishedAt ?? '',
      participationCount: widget.inicial?.participationCount ?? 0,
      bingoRows: _bingoRows,
      bingoColumns: _bingoColumns,
      bingoLineEnabled: _bingoLineEnabled,
      bingoLinePoints: int.tryParse(_bingoLinePointsController.text) ?? 0,
      bingoLineAwardMode: _bingoLineAwardMode,
      bingoLineScope: _bingoLineScope,
      bingoFullEnabled: _bingoFullEnabled,
      bingoFullPoints: int.tryParse(_bingoFullPointsController.text) ?? 0,
      bingoFullAwardMode: _bingoFullAwardMode,
      bingoFullScope: _bingoFullScope,
      bingoLineRows: _bingoLineRows,
      bingoLineColumns: _bingoLineColumns,
      bingoLineDiagonals: _bingoLineDiagonals,
    );

    Navigator.of(context).pop(repte);
  }

  List<BingoCasellaRepte> _crearCasellesBingo() {
    if (_tipusSeleccionat != TipusRepte.bingo) {
      return const [];
    }

    return List.generate(_bingoControllers.length, (index) {
      final valor = _bingoControllers[index].text.trim();
      final tipus = _bingoTipus[index];
      final llibres = tipus == 'book'
          ? _bingoLlibres[index].take(1).toList()
          : const <LlibreCataleg>[];
      final titol = _resumCasella(index);
      return BingoCasellaRepte(
        id: '${widget.generarId()}_bingo_$index',
        titol: titol.isEmpty
            ? '${AppTexts.repteCasellaBingo} ${index + 1}'
            : titol,
        descripcio: titol,
        llibres: llibres.map(_llibreRepte).toList(),
        tipusCondicio: tipus,
        valorCondicio: valor,
      );
    });
  }

  String? _validarBingo() {
    if (_tipusSeleccionat != TipusRepte.bingo) return null;
    _bingoErrors.clear();
    for (var i = 0; i < _bingoControllers.length; i++) {
      final tipus = _bingoTipus[i];
      final valor = _bingoControllers[i].text.trim();
      if (tipus == 'book' && _bingoLlibres[i].isEmpty) {
        _bingoErrors[i] = 'Selecciona un llibre.';
      }
      if ([
            'genre',
            'author',
            'language',
            'recommendation',
            'free',
          ].contains(tipus) &&
          valor.isEmpty) {
        _bingoErrors[i] = switch (tipus) {
          'genre' => 'Selecciona un gènere.',
          'author' => 'Indica l’autor o autora.',
          'language' => 'Selecciona un idioma.',
          'recommendation' => 'Selecciona un tipus de recomanació.',
          _ => 'Escriu la condició.',
        };
      }
      if (tipus == 'min_pages' && ((int.tryParse(valor) ?? 0) < 1)) {
        _bingoErrors[i] = 'Introduïx un nombre mínim de pàgines vàlid.';
      }
    }
    return _bingoErrors.isEmpty
        ? null
        : 'Hi ha ${_bingoErrors.length} caselles pendents de configurar.';
  }

  String _etiquetaTipus(String tipus) =>
      const {
        'book': 'Llibre concret',
        'genre': 'Gènere',
        'author': 'Autor/a',
        'language': 'Idioma',
        'min_pages': 'Mínim de pàgines',
        'comic': 'Còmic',
        'poetry': 'Poesia',
        'recommendation': 'Recomanació',
        'free': 'Condició lliure',
      }[tipus] ??
      tipus;

  String _resumCasella(int index) {
    final tipus = _bingoTipus[index];
    final valor = _bingoControllers[index].text.trim();
    if (tipus == 'book' && _bingoLlibres[index].isNotEmpty) {
      return _bingoLlibres[index].first.titol;
    }
    if (tipus == 'comic') return 'Qualsevol còmic validat';
    if (tipus == 'poetry') return 'Qualsevol llibre de poesia validat';
    if (tipus == 'min_pages' && valor.isNotEmpty) return '$valor pàgines';
    return valor.isEmpty ? '${AppTexts.repteCasellaBingo} ${index + 1}' : valor;
  }

  List<Widget> _campsCasellaBingo(int index) {
    final tipus = _bingoTipus[index];
    final llibres = _bingoLlibres[index];
    final controller = _bingoControllers[index];
    final fila = (index ~/ _bingoColumns) + 1;
    final columna = (index % _bingoColumns) + 1;
    TextFormField textField(
      String label, {
      bool numeric = false,
      int maxLines = 1,
    }) => TextFormField(
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
    final widgets = <Widget>[
      Text(
        'F$fila · C$columna',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      Text(
        'Casella ${index + 1} de ${_bingoControllers.length}',
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
      DropdownButton<String>(
        isExpanded: true,
        menuMaxHeight: 320,
        value: tipus,
        items:
            const [
                  'book',
                  'genre',
                  'author',
                  'language',
                  'min_pages',
                  'comic',
                  'poetry',
                  'recommendation',
                  'free',
                ]
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(_etiquetaTipus(value)),
                  ),
                )
                .toList(),
        onChanged: (value) => setState(() {
          _bingoTipus[index] = value ?? 'free';
          _bingoErrors.remove(index);
        }),
      ),
      const SizedBox(height: 6),
    ];
    switch (tipus) {
      case 'book':
        if (llibres.isNotEmpty) {
          final llibre = llibres.first;
          widgets.addAll([
            Text(
              llibre.titol,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (llibre.autor.isNotEmpty) Text(llibre.autor),
            if (llibre.isbn.isNotEmpty) Text('ISBN ${llibre.isbn}'),
            TextButton.icon(
              onPressed: () => setState(llibres.clear),
              icon: const Icon(Icons.close),
              label: const Text('Llevar llibre'),
            ),
          ]);
        }
        widgets.add(
          OutlinedButton.icon(
            onPressed: () => _seleccionarLlibresCasella(index),
            icon: const Icon(Icons.menu_book_rounded, size: 16),
            label: Text(llibres.isEmpty ? 'Triar llibre' : 'Substituir llibre'),
          ),
        );
      case 'genre':
        widgets.add(
          DropdownButtonFormField<String>(
            initialValue: controller.text.isEmpty ? null : controller.text,
            decoration: const InputDecoration(labelText: 'Gènere'),
            items:
                const [
                      'Aventura',
                      'Misteri',
                      'Fantasia',
                      'Ciència-ficció',
                      'Històric',
                      'Humor',
                      'Poesia',
                      'Teatre',
                      'Còmic',
                      'Biografia',
                      'Altres',
                    ]
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
            onChanged: (value) => controller.text = value ?? '',
          ),
        );
      case 'author':
        widgets.add(textField('Autor o autora'));
      case 'language':
        widgets.add(
          DropdownButtonFormField<String>(
            initialValue: controller.text.isEmpty ? null : controller.text,
            decoration: const InputDecoration(labelText: 'Idioma'),
            items:
                const {
                      'val': 'Valencià',
                      'es': 'Castellà',
                      'en': 'Anglés',
                      'fr': 'Francés',
                      'other': 'Altres',
                    }.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
            onChanged: (value) => controller.text = value ?? '',
          ),
        );
      case 'min_pages':
        widgets.add(textField('Nombre mínim de pàgines', numeric: true));
      case 'comic':
        widgets.add(const Text('Es completarà amb qualsevol còmic validat.'));
      case 'poetry':
        widgets.add(
          const Text('Es completarà amb qualsevol llibre de poesia validat.'),
        );
      case 'recommendation':
        widgets.add(
          DropdownButtonFormField<String>(
            initialValue: controller.text.isEmpty ? null : controller.text,
            decoration: const InputDecoration(
              labelText: 'Tipus de recomanació',
            ),
            items:
                const {
                      'peer': 'Company o companya',
                      'teacher': 'Professorat',
                      'library': 'Biblioteca o centre',
                      'any': 'Qualsevol recomanació',
                    }.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
            onChanged: (value) => controller.text = value ?? '',
          ),
        );
      case 'free':
        widgets.add(textField('Escriu la condició', maxLines: 3));
    }
    if (tipus != 'book' && llibres.isNotEmpty) {
      widgets.add(
        const Text('El llibre anterior no s’enviarà amb esta condició.'),
      );
    }
    if (_bingoErrors[index] case final error?) {
      widgets.add(Text(error, style: const TextStyle(color: Colors.red)));
    }
    return widgets;
  }

  String _explicacioPremi({
    required String mode,
    required String scope,
    required TextEditingController points,
  }) {
    final value = int.tryParse(points.text);
    final reward = value == null ? 'la recompensa oficial' : '$value punts';
    if (mode == 'all') {
      return value == null
          ? AppTexts.recompensaTotes
          : 'Totes les persones que completen esta fita rebran $reward.';
    }
    if (scope == 'centre') {
      return value == null
          ? AppTexts.recompensaCentre
          : 'Només la primera persona de tot el centre que complete esta fita rebrà $reward.';
    }
    if (scope == 'challenge') {
      return value == null
          ? '${AppTexts.recompensaComunitat} ${AppTexts.repteComunitariAvis}'
          : 'Només la primera persona de tota la comunitat Joc Lector que complete esta fita '
                'rebrà $reward. ${AppTexts.repteComunitariAvis}';
    }
    return value == null
        ? AppTexts.recompensaClasse
        : 'La primera persona de cada classe que complete esta fita rebrà $reward. '
              'Cada classe tindrà una persona guanyadora independent.';
  }

  String get _modeCompletatSeleccionat {
    switch (_tipusSeleccionat) {
      case TipusRepte.periode:
        return _condicioPeriode;
      case TipusRepte.colleccio:
        return _modeColleccio;
      case TipusRepte.lecturesConcretes:
        return _modeLecturesConcretes;
      case TipusRepte.bingo:
        return _modeBingo;
      default:
        return ModeCompletatRepte.totes;
    }
  }

  String get _hintTitolRepte {
    switch (_tipusSeleccionat) {
      case TipusRepte.llibres:
        return AppTexts.repteHintTitolLlibres;
      case TipusRepte.pagines:
        return AppTexts.repteHintTitolPagines;
      case TipusRepte.ressenyes:
        return AppTexts.repteHintTitolRessenyes;
      case TipusRepte.periode:
        return AppTexts.repteHintTitolPeriode;
      case TipusRepte.colleccio:
        return AppTexts.repteHintTitolColleccio;
      case TipusRepte.lecturesConcretes:
        return AppTexts.repteHintTitolLecturesConcretes;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteHintTitolGimcana;
      case TipusRepte.enigma:
        return AppTexts.repteHintTitolEnigma;
      case TipusRepte.bingo:
        return AppTexts.repteHintTitolBingo;
      case TipusRepte.personalitzat:
        return AppTexts.repteHintTitolPersonalitzat;
      default:
        return AppTexts.titolRepteHint;
    }
  }

  String get _hintDescripcioRepte {
    switch (_tipusSeleccionat) {
      case TipusRepte.llibres:
        return AppTexts.repteHintDescripcioLlibres;
      case TipusRepte.pagines:
        return AppTexts.repteHintDescripcioPagines;
      case TipusRepte.ressenyes:
        return AppTexts.repteHintDescripcioRessenyes;
      case TipusRepte.periode:
        return AppTexts.repteHintDescripcioPeriode;
      case TipusRepte.colleccio:
        return AppTexts.repteHintDescripcioColleccio;
      case TipusRepte.lecturesConcretes:
        return AppTexts.repteHintDescripcioLecturesConcretes;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteHintDescripcioGimcana;
      case TipusRepte.enigma:
        return AppTexts.repteHintDescripcioEnigma;
      case TipusRepte.bingo:
        return AppTexts.repteHintDescripcioBingo;
      case TipusRepte.personalitzat:
        return AppTexts.repteHintDescripcioPersonalitzat;
      default:
        return AppTexts.descripcioRepteHint;
    }
  }

  String get _descripcioFinalRepte {
    final descripcioManual = _descripcioController.text.trim();

    return descripcioManual.isEmpty
        ? _descripcioAutomaticaRepte
        : descripcioManual;
  }

  String get _descripcioAutomaticaRepte {
    switch (_tipusSeleccionat) {
      case TipusRepte.llibres:
        return AppTexts.repteDescAutoLlibres;
      case TipusRepte.pagines:
        return AppTexts.repteDescAutoPagines;
      case TipusRepte.ressenyes:
        return AppTexts.repteDescAutoRessenyes;
      case TipusRepte.periode:
        return _descripcioAutomaticaPeriode;
      case TipusRepte.colleccio:
        return _modeColleccio == ModeCompletatRepte.totes
            ? AppTexts.repteDescAutoColleccioTotes
            : AppTexts.repteDescAutoColleccioMinim;
      case TipusRepte.lecturesConcretes:
        return _modeLecturesConcretes == ModeCompletatRepte.totes
            ? AppTexts.repteDescAutoLecturesConcretesTotes
            : AppTexts.repteDescAutoLecturesConcretesMinim;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteDescAutoGimcana;
      case TipusRepte.enigma:
        return AppTexts.repteDescAutoEnigma;
      case TipusRepte.bingo:
        return _descripcioAutomaticaBingo;
      case TipusRepte.personalitzat:
        return AppTexts.repteDescAutoPersonalitzat;
      default:
        return AppTexts.descripcioRepteHint;
    }
  }

  String get _descripcioAutomaticaPeriode {
    switch (_condicioPeriode) {
      case ModeCompletatRepte.periodeQualsevolLectura:
        return AppTexts.repteDescAutoPeriodeQualsevolLectura;
      case ModeCompletatRepte.periodeRessenyaRevisada:
        return AppTexts.repteDescAutoPeriodeRessenyaRevisada;
      case ModeCompletatRepte.periodeLecturaRevisada:
      default:
        return AppTexts.repteDescAutoPeriodeLecturaRevisada;
    }
  }

  String get _descripcioAutomaticaBingo {
    switch (_modeBingo) {
      case ModeCompletatRepte.linia:
        return AppTexts.repteDescAutoBingoLinia;
      case ModeCompletatRepte.cartoComplet:
        return AppTexts.repteDescAutoBingoCarto;
      default:
        return AppTexts.repteDescAutoBingoGeneric;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_titolPas),
      content: ResponsiveDialogBody(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            controller: _wizardScrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: (_pasActual + 1) / 4,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(999),
                  color: JocColors.green,
                  backgroundColor: JocColors.green.withValues(alpha: 0.14),
                ),
                const SizedBox(height: 16),
                _contingutPas(),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _pasActual == 0
              ? () => Navigator.of(context).pop()
              : () => setState(() => _pasActual--),
          child: Text(
            _pasActual == 0 ? AppTexts.cancelar : AppTexts.repteAnterior,
          ),
        ),
        FilledButton(
          onPressed: _pasActual == 3 ? _guardar : _avancarPas,
          child: Text(
            _pasActual == 3 ? AppTexts.repteGuardar : AppTexts.repteSeguent,
          ),
        ),
      ],
    );
  }

  String get _titolPas {
    switch (_pasActual) {
      case 0:
        return AppTexts.repteWizardTipusTitle;
      case 1:
        return AppTexts.repteWizardDadesTitle;
      case 2:
        return AppTexts.repteWizardConfiguracioTitle;
      default:
        return AppTexts.repteWizardResumTitle;
    }
  }

  void _avancarPas() {
    if (_pasActual == 1 && !_formKey.currentState!.validate()) {
      return;
    }
    if (_pasActual == 2) {
      final error = _validarBingo();
      if (error != null) {
        setState(() {});
        final first = _bingoErrors.keys.reduce((a, b) => a < b ? a : b);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_wizardScrollController.hasClients) return;
          final ratio = first / _bingoControllers.length;
          _wizardScrollController.animateTo(
            _wizardScrollController.position.maxScrollExtent * ratio,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
          );
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        return;
      }
    }

    setState(() {
      _pasActual++;
      if (_wizardScrollController.hasClients) _wizardScrollController.jumpTo(0);
    });
  }

  Widget _contingutPas() {
    switch (_pasActual) {
      case 0:
        return _pasTipus();
      case 1:
        return _pasDades();
      case 2:
        return _pasConfiguracio();
      default:
        return _pasResum();
    }
  }

  Widget _pasTipus() {
    return Column(
      children: TipusRepte.tots.map((tipus) {
        final seleccionat = tipus == _tipusSeleccionat;

        return Card(
          elevation: 0,
          color: seleccionat
              ? JocColors.green.withValues(alpha: 0.10)
              : JocColors.card,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: seleccionat
                  ? JocColors.green
                  : JocColors.green.withValues(alpha: 0.14),
            ),
          ),
          child: ListTile(
            leading: Icon(_iconaTipusDialog(tipus), color: JocColors.green),
            title: Text(
              TipusRepte.label(tipus),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(_descripcioTipus(tipus)),
            trailing: seleccionat
                ? const Icon(Icons.check_circle_rounded, color: JocColors.green)
                : null,
            onTap: () => _canviarTipus(tipus),
          ),
        );
      }).toList(),
    );
  }

  Widget _pasDades() {
    return Column(
      children: [
        TextFormField(
          controller: _titolController,
          decoration: InputDecoration(
            labelText: AppTexts.titolRepte,
            hintText: _hintTitolRepte,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.title_rounded),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Cal indicar un títol.';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descripcioController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: AppTexts.descripcioRepte,
            hintText: _hintDescripcioRepte,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.description_rounded),
          ),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _triarData(true),
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: Text(
                  _dataInici != null
                      ? _formatData(_dataInici!)
                      : AppTexts.dataInici,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _triarData(false),
                icon: const Icon(Icons.event_rounded, size: 16),
                label: Text(
                  _dataFi != null ? _formatData(_dataFi!) : AppTexts.dataFi,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _pasConfiguracio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._campsEspecifics(),
        if (_mostraObjectiu) ...[
          TextFormField(
            controller: _objectiuController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: _labelObjectiu,
              hintText: AppTexts.objectiuRepteHint,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.flag_rounded),
              helperText: _ajudaObjectiu.isEmpty ? null : _ajudaObjectiu,
            ),
            validator: (value) {
              if (_tipusSeleccionat == TipusRepte.personalitzat &&
                  (value == null || value.trim().isEmpty)) {
                return null;
              }
              if (value == null || value.trim().isEmpty) {
                return 'Cal indicar un objectiu.';
              }
              final num = int.tryParse(value.trim());
              if (num == null || num <= 0) {
                return 'Cal un número positiu.';
              }
              return null;
            },
          ),
        ] else if (_ajudaObjectiu.isNotEmpty &&
            _tipusSeleccionat != TipusRepte.periode)
          _textAjuda(_ajudaObjectiu),
      ],
    );
  }

  Widget _pasResum() {
    final objectiu = _objectiuResum;
    final dates = [
      if (_dataInici != null)
        '${AppTexts.dataInici}: ${_formatData(_dataInici!)}',
      if (_dataFi != null) '${AppTexts.dataFi}: ${_formatData(_dataFi!)}',
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _resumFila(AppTexts.titolRepte, _titolController.text.trim()),
        _resumFila(AppTexts.tipusRepte, TipusRepte.label(_tipusSeleccionat)),
        _resumFila(AppTexts.repteDescripcioFinal, _descripcioFinalRepte),
        if (dates.isNotEmpty) _resumFila('Dates', dates),
        _resumFila(AppTexts.objectiuRepte, objectiu),
        ..._resumConfiguracio(),
        const SizedBox(height: 16),
        Card(
          color: JocColors.green.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Puntuació',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._scorePreview.lines.map(Text.new),
                Text(
                  'Bonificació màxima del repte: ${_scorePreview.maximumPoints} punts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cada lectura validada suma 2 punts lectors.'
                  '${_tipusSeleccionat == TipusRepte.colleccio ? '\nPuntuació total possible: ${_scorePreview.maximumPoints + (_scorePreviewRequiredItems * ChallengeScoringRules.readingPoints)} punts.' : ''}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _resumConfiguracio() {
    switch (_tipusSeleccionat) {
      case TipusRepte.colleccio:
        final categories = _separarValors(_etiquetesController.text);
        return [
          _resumFila(AppTexts.repteResumEtiquetes, categories.join(', ')),
          _resumFila('Lectures per categoria', '$_lecturesPerCategoria'),
          _resumFila(
            'Total mínim',
            '${categories.length * _lecturesPerCategoria} lectures',
          ),
        ];
      case TipusRepte.lecturesConcretes:
        final valors = _llibresObjectiu.isNotEmpty
            ? _llibresObjectiu.map((llibre) => llibre.titol).toList()
            : _separarValors(_llibresObjectiuController.text);
        return [
          _resumFila(AppTexts.repteResumEtiquetes, valors.join(', ')),
          _resumFila(AppTexts.repteResumModeCompletat, _labelModeActual),
        ];
      case TipusRepte.periode:
        return [
          _resumFila(AppTexts.repteCondicioPeriode, _labelCondicioPeriode),
        ];
      case TipusRepte.atrapaBandera:
        return [
          _resumFila(AppTexts.repteResumFites, '${_fitesGimcana.length}'),
        ];
      case TipusRepte.enigma:
        return [_resumFila(TipusRepte.label(TipusRepte.enigma), '1')];
      case TipusRepte.bingo:
        final casellesAmbLlibres = _bingoLlibres
            .where((llibres) => llibres.isNotEmpty)
            .length;
        return [
          _resumFila(
            AppTexts.repteResumCaselles,
            '${_bingoControllers.length}',
          ),
          _resumFila('Caselles amb llibres', '$casellesAmbLlibres'),
          _resumFila(
            AppTexts.repteResumModeCompletat,
            _modeBingo == ModeCompletatRepte.linia
                ? AppTexts.repteCompletarLinia
                : AppTexts.repteCompletarCarto,
          ),
        ];
      default:
        return [];
    }
  }

  String get _objectiuResum {
    if (_tipusSeleccionat == TipusRepte.colleccio) {
      return '${_separarValors(_etiquetesController.text).length * _lecturesPerCategoria}';
    }

    if (_tipusSeleccionat == TipusRepte.atrapaBandera) {
      return '${_fitesGimcana.length}';
    }

    if (_tipusSeleccionat == TipusRepte.bingo) {
      return '${_bingoControllers.length}';
    }

    if (_tipusSeleccionat == TipusRepte.periode) {
      return '1';
    }

    if (_tipusSeleccionat == TipusRepte.personalitzat &&
        _objectiuController.text.trim().isEmpty) {
      return AppTexts.repteObjectiuOpcional;
    }

    return _objectiuController.text.trim();
  }

  ChallengeScorePreview get _scorePreview {
    final requiredItems = _scorePreviewRequiredItems;
    return ChallengeScoringRules.preview(
      type: _tipusSeleccionat,
      requiredItems: requiredItems,
    );
  }

  int get _scorePreviewRequiredItems {
    var requiredItems = int.tryParse(_objectiuController.text.trim()) ?? 0;
    if (_tipusSeleccionat == TipusRepte.colleccio) {
      final categories = _separarValors(_etiquetesController.text).length;
      requiredItems = categories * _lecturesPerCategoria;
    } else if (_tipusSeleccionat == TipusRepte.lecturesConcretes) {
      final books = _llibresObjectiu.isNotEmpty
          ? _llibresObjectiu.length
          : _separarValors(_llibresObjectiuController.text).length;
      if (_modeLecturesConcretes == ModeCompletatRepte.totes) {
        requiredItems = books;
      } else if (books > 0) {
        requiredItems = requiredItems.clamp(0, books);
      }
    } else if (_tipusSeleccionat == TipusRepte.atrapaBandera) {
      requiredItems = _fitesGimcana.length;
    }
    return requiredItems;
  }

  String get _labelModeActual {
    if (_tipusSeleccionat == TipusRepte.colleccio) {
      return _modeColleccio == ModeCompletatRepte.totes
          ? AppTexts.repteCompletarTotesCategories
          : AppTexts.repteCompletarMinim;
    }

    if (_tipusSeleccionat == TipusRepte.lecturesConcretes) {
      return _modeLecturesConcretes == ModeCompletatRepte.totes
          ? AppTexts.repteLlegirTots
          : AppTexts.repteLlegirMinim;
    }

    return '';
  }

  String get _labelCondicioPeriode {
    switch (_condicioPeriode) {
      case ModeCompletatRepte.periodeQualsevolLectura:
        return AppTexts.reptePeriodeQualsevolLectura;
      case ModeCompletatRepte.periodeRessenyaRevisada:
        return AppTexts.reptePeriodeRessenyaRevisada;
      case ModeCompletatRepte.periodeLecturaRevisada:
      default:
        return AppTexts.reptePeriodeLecturaRevisada;
    }
  }

  Widget _resumFila(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(child: Text(valor.isEmpty ? '-' : valor)),
        ],
      ),
    );
  }

  String _descripcioTipus(String tipus) {
    switch (tipus) {
      case TipusRepte.llibres:
        return AppTexts.repteAjudaLlibresRevisats;
      case TipusRepte.pagines:
        return AppTexts.repteAjudaPaginesRevisades;
      case TipusRepte.ressenyes:
        return AppTexts.repteAjudaRessenyesRevisades;
      case TipusRepte.periode:
        return AppTexts.reptePeriodeAjuda;
      case TipusRepte.colleccio:
        return AppTexts.repteColleccioDescripcio;
      case TipusRepte.lecturesConcretes:
        return AppTexts.repteLecturesConcretesDescripcio;
      case TipusRepte.atrapaBandera:
        return AppTexts.repteGimcanaDescripcio;
      case TipusRepte.enigma:
        return AppTexts.repteEnigmaDescripcio;
      case TipusRepte.bingo:
        return AppTexts.repteBingoDescripcio;
      case TipusRepte.personalitzat:
        return AppTexts.reptePersonalitzatDescripcio;
      default:
        return '';
    }
  }

  IconData _iconaTipusDialog(String tipus) {
    switch (tipus) {
      case TipusRepte.llibres:
        return Icons.menu_book_rounded;
      case TipusRepte.pagines:
        return Icons.description_rounded;
      case TipusRepte.ressenyes:
        return Icons.rate_review_rounded;
      case TipusRepte.periode:
        return Icons.calendar_month_rounded;
      case TipusRepte.colleccio:
        return Icons.collections_bookmark_rounded;
      case TipusRepte.lecturesConcretes:
        return Icons.bookmarks_rounded;
      case TipusRepte.atrapaBandera:
        return Icons.route_rounded;
      case TipusRepte.enigma:
        return Icons.psychology_alt_rounded;
      case TipusRepte.bingo:
        return Icons.grid_view_rounded;
      case TipusRepte.personalitzat:
        return Icons.extension_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  List<Widget> _campsEspecifics() {
    switch (_tipusSeleccionat) {
      case TipusRepte.colleccio:
        return [
          _textAjuda(AppTexts.repteColleccioDescripcio),
          const SizedBox(height: 12),
          const Text(
            'Categories',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categoriesHabituals.map((categoria) {
              final seleccionada = _separarValors(
                _etiquetesController.text,
              ).any((item) => item.toLowerCase() == categoria.toLowerCase());
              return FilterChip(
                label: Text(categoria),
                selected: seleccionada,
                onSelected: (value) => _alternarCategoria(categoria, value),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _altraCategoriaController,
                  decoration: const InputDecoration(
                    labelText: 'Altra categoria',
                    hintText: 'Escriu-la només si no està en la llista',
                    border: OutlineInputBorder(),
                  ),
                  onFieldSubmitted: (_) => _afegirAltraCategoria(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Afegir categoria',
                onPressed: _afegirAltraCategoria,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Lectures necessàries per categoria',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Reduir',
                onPressed: _lecturesPerCategoria > 1
                    ? () => setState(() => _lecturesPerCategoria--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_lecturesPerCategoria',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                tooltip: 'Augmentar',
                onPressed: _lecturesPerCategoria < 3
                    ? () => setState(() => _lecturesPerCategoria++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          _textAjuda(
            'Indica quantes lectures haurà de validar l’alumnat en cadascuna de les categories.',
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final categories = _separarValors(
                _etiquetesController.text,
              ).length;
              final total = categories * _lecturesPerCategoria;
              return _textAjuda(
                categories == 0
                    ? 'Selecciona almenys una categoria.'
                    : 'Caldrà validar $_lecturesPerCategoria ${_lecturesPerCategoria == 1 ? 'lectura' : 'lectures'} de cadascuna de les $categories ${categories == 1 ? 'categoria' : 'categories'}.\nTotal mínim: $total ${total == 1 ? 'lectura' : 'lectures'}.\nCada lectura comptarà en una única categoria d’este repte.',
              );
            },
          ),
          const SizedBox(height: 12),
        ];
      case TipusRepte.lecturesConcretes:
        return [
          OutlinedButton.icon(
            onPressed: _seleccionarLlibresObjectiu,
            icon: const Icon(Icons.bookmarks_rounded),
            label: Text(
              _llibresObjectiu.isEmpty
                  ? 'Seleccionar llibres del catàleg'
                  : '${_llibresObjectiu.length} llibre/s seleccionat/s',
            ),
          ),
          const SizedBox(height: 8),
          if (_llibresObjectiu.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _llibresObjectiu
                  .map(
                    (llibre) => Chip(
                      label: Text(llibre.titol),
                      onDeleted: () {
                        setState(() => _llibresObjectiu.remove(llibre));
                      },
                    ),
                  )
                  .toList(),
            )
          else
            TextFormField(
              controller: _llibresObjectiuController,
              decoration: const InputDecoration(
                labelText: AppTexts.repteLlibresObjectiu,
                hintText: AppTexts.repteLlibresObjectiuHint,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.bookmarks_rounded),
              ),
            ),
          const SizedBox(height: 8),
          _textAjuda(
            'Selecciona un o més llibres del catàleg. Joc Lector comptarà les lectures acceptades d’estos llibres.',
          ),
          const SizedBox(height: 12),
          _textAjuda(_descripcioAutomaticaRepte),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: ModeCompletatRepte.totes,
                label: Text(AppTexts.repteLlegirTots),
                icon: Icon(Icons.done_all_rounded),
              ),
              ButtonSegment(
                value: ModeCompletatRepte.minim,
                label: Text(AppTexts.repteLlegirMinim),
                icon: Icon(Icons.flag_rounded),
              ),
            ],
            selected: {_modeLecturesConcretes},
            onSelectionChanged: (value) {
              setState(() => _modeLecturesConcretes = value.first);
            },
          ),
          const SizedBox(height: 12),
        ];
      case TipusRepte.periode:
        return [
          _textAjuda(AppTexts.reptePeriodeAjuda),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _condicioPeriode,
            decoration: const InputDecoration(
              labelText: AppTexts.repteCondicioPeriode,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.rule_rounded),
            ),
            items: const [
              DropdownMenuItem(
                value: ModeCompletatRepte.periodeLecturaRevisada,
                child: Text(AppTexts.reptePeriodeLecturaRevisada),
              ),
              DropdownMenuItem(
                value: ModeCompletatRepte.periodeQualsevolLectura,
                child: Text(AppTexts.reptePeriodeQualsevolLectura),
              ),
              DropdownMenuItem(
                value: ModeCompletatRepte.periodeRessenyaRevisada,
                child: Text(AppTexts.reptePeriodeRessenyaRevisada),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _condicioPeriode = value);
              }
            },
          ),
          const SizedBox(height: 12),
          _textAjuda(_descripcioAutomaticaRepte),
        ];
      case TipusRepte.atrapaBandera:
        return [
          _textAjuda(AppTexts.repteAjudaFites),
          const SizedBox(height: 12),
          ...List.generate(_fitesGimcana.length, (index) {
            final fita = _fitesGimcana[index];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              color: JocColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: JocColors.green.withValues(alpha: 0.16),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextFormField(
                      controller: fita.titol,
                      decoration: InputDecoration(
                        labelText: '${AppTexts.repteTitolFita} ${index + 1}',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.flag_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: fita.descripcio,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: AppTexts.repteDescripcioFita,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.task_alt_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: fita.evidencia,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: AppTexts.repteEvidenciaFita,
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => _fitesGimcana.add(_FitaDraft()));
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppTexts.repteAfegirFita),
            ),
          ),
        ];
      case TipusRepte.enigma:
        return [
          TextFormField(
            controller: _preguntaEnigmaController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: AppTexts.reptePreguntaEnigma,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.psychology_alt_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _respostaEnigmaController,
            decoration: const InputDecoration(
              labelText: AppTexts.repteRespostaEsperada,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.key_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _justificacioEnigmaController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: AppTexts.repteJustificacioEnigma,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.fact_check_rounded),
            ),
          ),
          const SizedBox(height: 12),
        ];
      case TipusRepte.bingo:
        return [
          _textAjuda(AppTexts.repteBingoExplicacio),
          const SizedBox(height: 12),
          const Text(
            'Mida del cartó',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final size in const [3, 4, 5])
                ChoiceChip(
                  label: Text('$size × $size — ${size * size} caselles'),
                  selected: _bingoRows == size && _bingoColumns == size,
                  onSelected: (_) => _canviarMidaBingo(size, size),
                ),
              DropdownButton<int>(
                value: _bingoRows,
                items: [if (_bingoRows == 1) 1, 2, 3, 4, 5, 6]
                    .map(
                      (v) =>
                          DropdownMenuItem(value: v, child: Text('$v files')),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _canviarMidaBingo(v, _bingoColumns);
                },
              ),
              DropdownButton<int>(
                value: _bingoColumns,
                items: [if (_bingoColumns == 1) 1, 2, 3, 4, 5, 6]
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text('$v columnes'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) _canviarMidaBingo(_bingoRows, v);
                },
              ),
            ],
          ),
          Text('Total: ${_bingoRows * _bingoColumns} caselles'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _bingoControllers.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: constraints.maxWidth < 480 ? 2 : _bingoColumns,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: JocColors.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _bingoErrors.containsKey(index)
                          ? Colors.red
                          : JocColors.green.withValues(alpha: 0.22),
                      width: _bingoErrors.containsKey(index) ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _campsCasellaBingo(index),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: _bingoLineEnabled,
            onChanged: (v) => setState(() => _bingoLineEnabled = v),
            title: const Text('Recompensa per completar una línia'),
          ),
          if (_bingoLineEnabled) ...[
            ListTile(
              leading: const Icon(Icons.stars_rounded),
              title: const Text('Recompensa oficial'),
              subtitle: Text(
                _bingoLinePointsController.text.isEmpty
                    ? AppTexts.recompensaCalculAutomatic
                    : '${_bingoLinePointsController.text} punts lectors · recompensa oficial',
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: _bingoLineAwardMode,
              decoration: const InputDecoration(labelText: 'Modalitat'),
              items: const [
                DropdownMenuItem(
                  value: 'all',
                  child: Text('Totes les persones'),
                ),
                DropdownMenuItem(
                  value: 'first',
                  child: Text('Només la primera persona'),
                ),
              ],
              onChanged: (v) =>
                  setState(() => _bingoLineAwardMode = v ?? 'first'),
            ),
            if (_bingoLineAwardMode == 'first')
              DropdownButtonFormField<String>(
                initialValue: _bingoLineScope,
                decoration: const InputDecoration(
                  labelText: 'Àmbit de competició',
                ),
                items: const [
                  DropdownMenuItem(value: 'class', child: Text('Cada classe')),
                  DropdownMenuItem(
                    value: 'centre',
                    enabled: false,
                    child: Text(
                      'Tot el centre — no disponible per a un repte de classe',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'challenge',
                    enabled: false,
                    child: Text('Tota la comunitat Joc Lector — Pròximament'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _bingoLineScope = v ?? 'class'),
              ),
            Text(
              _explicacioPremi(
                mode: _bingoLineAwardMode,
                scope: _bingoLineScope,
                points: _bingoLinePointsController,
              ),
            ),
            Wrap(
              children: [
                FilterChip(
                  label: const Text('Files'),
                  selected: _bingoLineRows,
                  onSelected: (v) => setState(() => _bingoLineRows = v),
                ),
                FilterChip(
                  label: const Text('Columnes'),
                  selected: _bingoLineColumns,
                  onSelected: (v) => setState(() => _bingoLineColumns = v),
                ),
                FilterChip(
                  label: const Text('Diagonals'),
                  selected: _bingoLineDiagonals,
                  onSelected: (v) => setState(() => _bingoLineDiagonals = v),
                ),
              ],
            ),
          ],
          SwitchListTile(
            value: _bingoFullEnabled,
            onChanged: (v) => setState(() => _bingoFullEnabled = v),
            title: const Text('Recompensa per completar tot el cartó'),
          ),
          if (_bingoFullEnabled) ...[
            ListTile(
              leading: const Icon(Icons.stars_rounded),
              title: const Text('Recompensa oficial'),
              subtitle: Text(
                _bingoFullPointsController.text.isEmpty
                    ? AppTexts.recompensaCalculAutomatic
                    : '${_bingoFullPointsController.text} punts lectors · recompensa oficial',
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: _bingoFullAwardMode,
              decoration: const InputDecoration(labelText: 'Modalitat'),
              items: const [
                DropdownMenuItem(
                  value: 'all',
                  child: Text('Totes les persones'),
                ),
                DropdownMenuItem(
                  value: 'first',
                  child: Text('Només la primera persona'),
                ),
              ],
              onChanged: (v) =>
                  setState(() => _bingoFullAwardMode = v ?? 'first'),
            ),
            if (_bingoFullAwardMode == 'first')
              DropdownButtonFormField<String>(
                initialValue: _bingoFullScope,
                decoration: const InputDecoration(
                  labelText: 'Àmbit de competició',
                ),
                items: const [
                  DropdownMenuItem(value: 'class', child: Text('Cada classe')),
                  DropdownMenuItem(
                    value: 'centre',
                    enabled: false,
                    child: Text(
                      'Tot el centre — no disponible per a un repte de classe',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'challenge',
                    enabled: false,
                    child: Text('Tota la comunitat Joc Lector — Pròximament'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _bingoFullScope = v ?? 'class'),
              ),
            Text(
              _explicacioPremi(
                mode: _bingoFullAwardMode,
                scope: _bingoFullScope,
                points: _bingoFullPointsController,
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Text(AppTexts.recompensaAssignacio),
        ];
      case TipusRepte.personalitzat:
        return [
          TextFormField(
            controller: _accioPersonalitzadaController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: AppTexts.repteAccioPersonalitzada,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.task_alt_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _evidenciaPersonalitzadaController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: AppTexts.repteEvidenciaPersonalitzada,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.upload_file_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _criteriPersonalitzatController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: AppTexts.repteCriteriAcceptacio,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: 8),
          _textAjuda(AppTexts.repteAjudaPersonalitzat),
          const SizedBox(height: 12),
        ];
      default:
        return [];
    }
  }

  Widget _textAjuda(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
    );
  }
}

class _DialogSelectorLlibresCataleg extends StatefulWidget {
  const _DialogSelectorLlibresCataleg({required this.seleccionInicial});

  final List<LlibreCataleg> seleccionInicial;

  @override
  State<_DialogSelectorLlibresCataleg> createState() =>
      _DialogSelectorLlibresCatalegState();
}

class _DialogSelectorLlibresCatalegState
    extends State<_DialogSelectorLlibresCataleg> {
  final _cercaController = TextEditingController();
  List<LlibreCataleg> _cataleg = [];
  late List<LlibreCataleg> _seleccionats;
  bool _carregant = true;

  @override
  void initState() {
    super.initState();
    _seleccionats = List<LlibreCataleg>.from(widget.seleccionInicial);
    _carregarCataleg();
  }

  @override
  void dispose() {
    _cercaController.dispose();
    super.dispose();
  }

  Future<void> _carregarCataleg() async {
    var cataleg = <LlibreCataleg>[];
    try {
      cataleg = await CatalegLlibresService.sincronitzarCatalegOdoo();
    } catch (_) {
      cataleg = await CatalegLlibresService.carregarCataleg();
    }

    if (!mounted) return;
    setState(() {
      _cataleg = cataleg.where((llibre) => llibre.actiu).toList();
      _carregant = false;
    });
  }

  bool _estaSeleccionat(LlibreCataleg llibre) {
    return _seleccionats.any((item) => item.id == llibre.id);
  }

  void _toggle(LlibreCataleg llibre) {
    setState(() {
      if (_estaSeleccionat(llibre)) {
        _seleccionats.removeWhere((item) => item.id == llibre.id);
      } else {
        _seleccionats.add(llibre);
      }
    });
  }

  List<LlibreCataleg> get _filtrats {
    final query = CatalegLlibresService.normalitzarText(_cercaController.text);
    if (query.isEmpty) {
      return _cataleg;
    }

    return _cataleg.where((llibre) {
      final corpus = [
        llibre.titol,
        llibre.autor,
        llibre.isbn,
        llibre.editorial,
        llibre.etiquetes.join(' '),
      ].map(CatalegLlibresService.normalitzarText).join(' ');
      return corpus.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Seleccionar llibres'),
      content: ResponsiveDialogBody(
        list: true,
        child: Column(
          children: [
            TextField(
              controller: _cercaController,
              decoration: const InputDecoration(
                labelText: AppTexts.catalegBuscar,
                hintText: AppTexts.catalegBuscarHint,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _carregant
                  ? const Center(child: CircularProgressIndicator())
                  : _filtrats.isEmpty
                  ? const Center(child: Text(AppTexts.catalegSenseResultats))
                  : ListView.builder(
                      itemCount: _filtrats.length,
                      itemBuilder: (context, index) {
                        final llibre = _filtrats[index];
                        final seleccionat = _estaSeleccionat(llibre);
                        return CheckboxListTile(
                          value: seleccionat,
                          onChanged: (_) => _toggle(llibre),
                          title: Text(llibre.titol),
                          subtitle: Text(
                            [
                              if (llibre.autor.isNotEmpty) llibre.autor,
                              if (llibre.isbn.isNotEmpty) llibre.isbn,
                            ].join(' · '),
                          ),
                          secondary: Icon(
                            seleccionat
                                ? Icons.check_circle_rounded
                                : Icons.menu_book_rounded,
                            color: seleccionat ? JocColors.green : null,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppTexts.cancelar),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(_seleccionats),
          icon: const Icon(Icons.check_rounded),
          label: Text('Afegir (${_seleccionats.length})'),
        ),
      ],
    );
  }
}

class _FitaDraft {
  _FitaDraft();

  final titol = TextEditingController();
  final descripcio = TextEditingController();
  final evidencia = TextEditingController();

  void dispose() {
    titol.dispose();
    descripcio.dispose();
    evidencia.dispose();
  }
}
