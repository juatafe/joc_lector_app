import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/effective_student_session.dart';
import '../models/odoo_sync.dart';
import '../services/llibres_storage_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../services/privacy_local_data_service.dart';
import '../services/passaport_personal_storage_service.dart';
import '../services/odoo_api_service.dart';
import 'afegir_llibre_page.dart';
import 'alumne_reptes_page.dart';
import 'cataleg_llibres_page.dart';
import 'detall_llibre_page.dart';
import 'entrar_codi_page.dart';
import 'ranking_alumne_page.dart';

class PassaportPage extends StatefulWidget {
  const PassaportPage({
    super.key,
    required this.codiClasse,
    this.alumneId = '',
    this.alumneEtiqueta = '',
    this.codiAcces = '',
    this.delegatedToken = '',
    this.onExitDelegated,
    this.effectiveSession,
  });

  final String codiClasse;
  final String alumneId;
  final String alumneEtiqueta;
  final String codiAcces;
  final String delegatedToken;
  final Future<void> Function()? onExitDelegated;
  final EffectiveStudentSession? effectiveSession;

  @override
  State<PassaportPage> createState() => _PassaportPageState();
}

class _PassaportPageState extends State<PassaportPage> {
  final List<Llibre> _llibres = [];

  bool _carregant = true;
  bool _mostrarArxivats = false;
  String _cerca = '';
  OdooRankingMeu? _resumPunts;

  String get _codiStorage {
    if (widget.delegatedToken.isNotEmpty) {
      return 'delegated:${widget.alumneId}';
    }
    if (widget.codiAcces.isNotEmpty) {
      return widget.codiAcces;
    }

    return widget.codiClasse;
  }

  String get _usuariApp {
    final id = widget.alumneId.trim().toLowerCase();
    final alias = _aliasUsuari(widget.alumneEtiqueta);

    if (id.isNotEmpty && alias.isNotEmpty) {
      return '$id-$alias';
    }

    final desDeCodi = _usuariDesDeCodiAcces(widget.codiAcces);
    if (desDeCodi.isNotEmpty) {
      return desDeCodi;
    }

    return id;
  }

  String _usuariDesDeCodiAcces(String codi) {
    final parts = codi.trim().split('-');

    if (parts.length < 2) {
      return '';
    }

    final alias = _aliasUsuari(parts.first);
    final ordre = int.tryParse(parts[1]);

    if (alias.isEmpty || ordre == null) {
      return '';
    }

    return 'id${ordre.toString().padLeft(2, '0')}-$alias';
  }

  String _aliasUsuari(String text) {
    const accents = {
      'à': 'a',
      'á': 'a',
      'è': 'e',
      'é': 'e',
      'í': 'i',
      'ï': 'i',
      'ò': 'o',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ç': 'c',
    };

    var resultat = text.toLowerCase();
    resultat = resultat.replaceAll(RegExp(r'\bid\s*0*\d+\b'), '');
    resultat = resultat.replaceAll('·', ' ');

    accents.forEach((origen, desti) {
      resultat = resultat.replaceAll(origen, desti);
    });

    return resultat
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  @override
  void initState() {
    super.initState();
    _carregarLlibres();
    _carregarResumPunts();
  }

  Future<void> _carregarResumPunts() async {
    try {
      final session = widget.delegatedToken.isNotEmpty
          ? EffectiveStudentSession(
              token: widget.delegatedToken,
              studentId: widget.alumneId,
              origin: StudentSessionOrigin.teacherAssistance,
              institutional: true,
            )
          : await EffectiveStudentSession.resolve(
              delegatedSession: widget.effectiveSession,
            );
      if (!session.hasEffectiveStudentAccess) return;
      final summary = await OdooApiService().carregarResumPunts(
        token: session.token,
        appUid: session.studentId,
      );
      if (!mounted) return;
      setState(() => _resumPunts = summary);
    } catch (_) {
      // Les lectures continuen disponibles encara que falle el resum remot.
    }
  }

  String _araIso() {
    return DateTime.now().toIso8601String();
  }

  Future<void> _carregarLlibres() async {
    if (widget.delegatedToken.isNotEmpty) {
      try {
        final remote = await OdooApiService().carregarPassaport(
          token: widget.delegatedToken,
          appUid: widget.alumneId,
        );
        await LlibresStorageService.guardarLlibres(
          codiClasse: _codiStorage,
          llibres: remote,
        );
        if (!mounted) return;
        setState(() {
          _llibres
            ..clear()
            ..addAll(remote);
          _carregant = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _carregant = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La sessió d’assistència ha caducat.')),
        );
      }
      return;
    }
    final llibresClasse = await LlibresStorageService.carregarLlibres(
      _codiStorage,
    );

    final llibresPersonals =
        await PassaportPersonalStorageService.carregarLlibres();

    if (!mounted) return;

    setState(() {
      _llibres
        ..clear()
        ..addAll(llibresClasse);
      _carregant = false;
    });

    if (llibresPersonals.isEmpty) {
      if (llibresClasse.isNotEmpty) {
        await PassaportPersonalStorageService.guardarLlibres(llibresClasse);
      }

      return;
    }

    final fusionats = PassaportPersonalStorageService.fusionar(
      base: llibresClasse,
      entrants: llibresPersonals,
    );

    final hiHaLlibresPerImportar = fusionats.length > llibresClasse.length;

    if (!hiHaLlibresPerImportar) {
      final personalActualitzat = PassaportPersonalStorageService.fusionar(
        base: llibresPersonals,
        entrants: llibresClasse,
      );

      await PassaportPersonalStorageService.guardarLlibres(personalActualitzat);
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preguntarImportarPassaportPersonal(llibresPersonals: llibresPersonals);
    });
  }

  Future<void> _guardarLlibres() async {
    await LlibresStorageService.guardarLlibres(
      codiClasse: _codiStorage,
      llibres: _llibres,
      sincronitzar: widget.delegatedToken.isEmpty,
    );

    if (widget.delegatedToken.isNotEmpty) {
      final result = await OdooApiService().sincronitzarLectures(
        token: widget.delegatedToken,
        appUid: widget.alumneId,
        lectures: _llibres,
      );
      _llibres
        ..clear()
        ..addAll(result.lectures);
      await LlibresStorageService.guardarLlibres(
        codiClasse: _codiStorage,
        llibres: _llibres,
        sincronitzar: false,
      );
      return;
    }

    final llibresPersonals =
        await PassaportPersonalStorageService.carregarLlibres();

    final passaportFusionat = PassaportPersonalStorageService.fusionar(
      base: llibresPersonals,
      entrants: _llibres,
    );

    await PassaportPersonalStorageService.guardarLlibres(passaportFusionat);
  }

  Future<void> _afegirLlibre() async {
    final llibre = await Navigator.of(
      context,
    ).push<Llibre>(MaterialPageRoute(builder: (_) => const AfegirLlibrePage()));

    if (llibre == null) {
      return;
    }

    await _incorporarLlibre(llibre);
  }

  Future<void> _incorporarLlibre(Llibre llibre) async {
    final ara = _araIso();

    final llibreNou = llibre.copyWith(
      codiClasse: widget.codiClasse,
      alumneId: widget.alumneId,
      alumneEtiqueta: widget.alumneEtiqueta,
      codiAcces: widget.codiAcces,
      dataAfegit: ara,
      dataActualitzacio: ara,
      syncStatus: LlibreSyncStatus.pendent,
      syncError: '',
      arxivat: false,
    );

    setState(() {
      _llibres.add(llibreNou);
    });

    await _guardarLlibres();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Llibre afegit: ${llibreNou.titol}')),
    );
  }

  Future<void> _obrirDetallLlibre(int index) async {
    final llibreActualitzat = await Navigator.of(context).push<Llibre>(
      MaterialPageRoute(
        builder: (_) => DetallLlibrePage(llibre: _llibres[index]),
      ),
    );

    if (llibreActualitzat == null) {
      return;
    }

    setState(() {
      _llibres[index] = llibreActualitzat.copyWith(
        dataActualitzacio: _araIso(),
        syncStatus: LlibreSyncStatus.pendent,
        syncError: '',
      );
    });

    await _guardarLlibres();
  }

  Future<void> _preguntarImportarPassaportPersonal({
    required List<Llibre> llibresPersonals,
  }) async {
    if (!mounted) return;

    final importar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.importarTitle),
          content: Text(AppTexts.importarText),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppTexts.importarAraNo),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppTexts.importarConfirmar),
            ),
          ],
        );
      },
    );

    if (importar != true) {
      return;
    }

    await _importarPassaportPersonal();
  }

  Future<void> _importarPassaportPersonal() async {
    final llibresPersonals =
        await PassaportPersonalStorageService.carregarLlibres();

    if (llibresPersonals.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.passaportSenseImportar)),
      );
      return;
    }

    final totalAbans = _llibres.length;

    final fusionats = PassaportPersonalStorageService.fusionar(
      base: _llibres,
      entrants: llibresPersonals,
    );

    final totalDespres = fusionats.length;
    final importats = totalDespres - totalAbans;

    setState(() {
      _llibres
        ..clear()
        ..addAll(fusionats);
    });

    await _guardarLlibres();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          importats == 0
              ? AppTexts.passaportJaImportat
              : '${AppTexts.passaportImportat} $importats llibre/s afegit/s.',
        ),
      ),
    );
  }

  Future<void> _canviarArxiu(int index, bool arxivar) async {
    setState(() {
      _llibres[index] = _llibres[index].copyWith(
        arxivat: arxivar,
        dataActualitzacio: _araIso(),
        syncStatus: LlibreSyncStatus.pendent,
        syncError: '',
      );
    });

    await _guardarLlibres();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          arxivar ? 'Llibre arxivat.' : 'Llibre recuperat de l’arxiu.',
        ),
      ),
    );
  }

  Future<void> _sincronitzarLectures() async {
    final sincronitzades = widget.delegatedToken.isNotEmpty
        ? (await OdooApiService().sincronitzarLectures(
            token: widget.delegatedToken,
            appUid: widget.alumneId,
            lectures: _llibres,
          )).lectures
        : await LlibresStorageService.sincronitzarLectures(
            codiClasse: _codiStorage,
            llibres: _llibres,
          );

    if (!mounted) return;

    setState(() {
      _llibres
        ..clear()
        ..addAll(sincronitzades);
    });

    final teErrors = sincronitzades.any(
      (llibre) => llibre.syncStatus == LlibreSyncStatus.error,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          teErrors
              ? AppTexts.lecturesSyncError
              : AppTexts.lecturesSincronitzades,
        ),
      ),
    );
  }

  Future<void> _tancarSessioAlumne() async {
    if (widget.onExitDelegated != null) {
      await widget.onExitDelegated!();
      return;
    }
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.tancarSessioAlumneTitle),
          content: const Text(AppTexts.tancarSessioAlumneText),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppTexts.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppTexts.tancarSessio),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    final state = await OdooBackendConfigService.carregar();
    try {
      await OdooApiService().tancarSessioAlumne(state.alumneToken);
    } catch (_) {
      // La neteja local és obligatòria encara que el servidor no responga.
    }
    await PrivacyLocalDataService.clearStudentSessionData();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppTexts.sessioAlumneTancada)));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const EntrarCodiPage()),
      (route) => false,
    );
  }

  void _obrirRanking() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            RankingAlumnePage(effectiveSession: widget.effectiveSession),
      ),
    );
  }

  void _obrirReptes() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AlumneReptesPage(
          codiClasse: widget.codiClasse,
          llibres: List<Llibre>.from(_llibres),
          delegatedToken: widget.delegatedToken,
          delegatedStudentId: widget.alumneId,
          onReadingAdded: _incorporarLlibre,
          effectiveSession: widget.effectiveSession,
        ),
      ),
    );
  }

  bool _coincideixAmbCerca(Llibre llibre, String query) {
    final text = [
      llibre.titol,
      llibre.autor,
      llibre.ressenya,
      llibre.evidenciaResum,
      llibre.evidenciaEscena,
      llibre.evidenciaPersonatge,
      llibre.evidenciaOpinio,
      llibre.dataInici,
      llibre.dataFi,
      LlibreEstat.label(llibre.estat),
      LlibreValidacio.label(llibre.validacio),
    ].join(' ').toLowerCase();

    return text.contains(query);
  }

  DateTime _dataOrdre(Llibre llibre) {
    final candidats = [
      llibre.dataActualitzacio,
      llibre.dataLectura,
      llibre.dataAfegit,
    ];

    for (final candidat in candidats) {
      final data = DateTime.tryParse(candidat);

      if (data != null) {
        return data;
      }
    }

    return DateTime(1900);
  }

  int _prioritat(Llibre llibre) {
    if (llibre.validacio == LlibreValidacio.calAmpliar) {
      return 0;
    }

    if (llibre.validacio == LlibreValidacio.noValidat) {
      return 1;
    }

    if (llibre.validacio == LlibreValidacio.pendent) {
      return 2;
    }

    if (llibre.estat == LlibreEstat.llegit &&
        llibre.validacio == LlibreValidacio.noEnviat) {
      return 3;
    }

    if (llibre.estat == LlibreEstat.llegint) {
      return 4;
    }

    if (llibre.estat == LlibreEstat.perLlegir) {
      return 5;
    }

    if (llibre.validacio == LlibreValidacio.validat) {
      return 6;
    }

    if (llibre.estat == LlibreEstat.abandonat) {
      return 7;
    }

    return 8;
  }

  List<int> _indexosVisibles() {
    final query = _cerca.trim().toLowerCase();
    final indexos = <int>[];

    for (var i = 0; i < _llibres.length; i++) {
      final llibre = _llibres[i];

      if (!_mostrarArxivats && llibre.arxivat) {
        continue;
      }

      if (query.isNotEmpty && !_coincideixAmbCerca(llibre, query)) {
        continue;
      }

      indexos.add(i);
    }

    indexos.sort((a, b) {
      final llibreA = _llibres[a];
      final llibreB = _llibres[b];

      final prioritatA = _prioritat(llibreA);
      final prioritatB = _prioritat(llibreB);

      if (prioritatA != prioritatB) {
        return prioritatA.compareTo(prioritatB);
      }

      return _dataOrdre(llibreB).compareTo(_dataOrdre(llibreA));
    });

    return indexos;
  }

  Color _colorFons(Llibre llibre) {
    if (llibre.arxivat) {
      return Colors.grey.shade100;
    }

    switch (llibre.validacio) {
      case LlibreValidacio.noValidat:
        return Colors.red.shade50;
      case LlibreValidacio.calAmpliar:
        return Colors.orange.shade50;
      case LlibreValidacio.pendent:
        return Colors.amber.shade50;
      case LlibreValidacio.validat:
        return Colors.green.shade50;
      case LlibreValidacio.noEnviat:
      default:
        return Colors.white;
    }
  }

  Color _colorEstat(Llibre llibre) {
    switch (llibre.validacio) {
      case LlibreValidacio.noValidat:
        return Colors.red.shade700;
      case LlibreValidacio.calAmpliar:
        return Colors.orange.shade800;
      case LlibreValidacio.pendent:
        return Colors.amber.shade900;
      case LlibreValidacio.validat:
        return const Color(0xFF3F7D58);
      case LlibreValidacio.noEnviat:
      default:
        return Colors.blueGrey.shade700;
    }
  }

  IconData _iconaValidacio(String validacio) {
    switch (validacio) {
      case LlibreValidacio.validat:
        return Icons.verified_rounded;
      case LlibreValidacio.calAmpliar:
        return Icons.edit_note_rounded;
      case LlibreValidacio.noValidat:
        return Icons.cancel_rounded;
      case LlibreValidacio.pendent:
        return Icons.hourglass_top_rounded;
      case LlibreValidacio.noEnviat:
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }

  Widget _xip({
    required String text,
    required IconData icon,
    required Color color,
  }) {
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

  IconData _iconaSync(String syncStatus) {
    switch (syncStatus) {
      case LlibreSyncStatus.sincronitzat:
        return Icons.cloud_done_rounded;
      case LlibreSyncStatus.error:
        return Icons.sync_problem_rounded;
      case LlibreSyncStatus.pendent:
      default:
        return Icons.sync_rounded;
    }
  }

  Color _colorSync(String syncStatus) {
    switch (syncStatus) {
      case LlibreSyncStatus.sincronitzat:
        return const Color(0xFF3F7D58);
      case LlibreSyncStatus.error:
        return Colors.red.shade700;
      case LlibreSyncStatus.pendent:
      default:
        return Colors.blue.shade700;
    }
  }

  String _textSync(String syncStatus) {
    switch (syncStatus) {
      case LlibreSyncStatus.sincronitzat:
        return AppTexts.syncSincronitzada;
      case LlibreSyncStatus.error:
        return AppTexts.syncError;
      case LlibreSyncStatus.pendent:
      default:
        return AppTexts.syncPendent;
    }
  }

  String? _explicacioEstats(Llibre llibre) {
    if (llibre.validacio == LlibreValidacio.validat &&
        llibre.syncStatus == LlibreSyncStatus.pendent) {
      return AppTexts.syncInfoValidadaNoEnviada;
    }

    if (llibre.validacio == LlibreValidacio.pendent &&
        llibre.syncStatus == LlibreSyncStatus.error) {
      return 'Lectura pendent de revisió i amb error de sincronització.';
    }

    return null;
  }

  Widget _buildLlibreCard(int originalIndex) {
    final llibre = _llibres[originalIndex];
    final colorEstat = _colorEstat(llibre);

    return Card(
      color: _colorFons(llibre),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorEstat.withValues(alpha: 0.25)),
      ),
      child: ListTile(
        leading: Icon(_iconaValidacio(llibre.validacio), color: colorEstat),
        title: Text(
          llibre.titol,
          style: TextStyle(
            fontWeight:
                llibre.validacio == LlibreValidacio.pendent ||
                    llibre.validacio == LlibreValidacio.calAmpliar ||
                    llibre.validacio == LlibreValidacio.noValidat
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${llibre.autor} · ${llibre.pagines} pàgines'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _xip(
                    text: 'Lectura: ${LlibreEstat.label(llibre.estat)}',
                    icon: Icons.flag_rounded,
                    color: Colors.blueGrey.shade700,
                  ),
                  _xip(
                    text:
                        'Validació: ${LlibreValidacio.label(llibre.validacio)}',
                    icon: _iconaValidacio(llibre.validacio),
                    color: colorEstat,
                  ),
                  _xip(
                    text: 'Sync: ${_textSync(llibre.syncStatus)}',
                    icon: _iconaSync(llibre.syncStatus),
                    color: _colorSync(llibre.syncStatus),
                  ),
                  if (llibre.valoracio > 0)
                    _xip(
                      text: '★ ${llibre.valoracio}',
                      icon: Icons.star_rounded,
                      color: const Color(0xFF3F7D58),
                    ),
                  if (llibre.arxivat)
                    _xip(
                      text: AppTexts.passaportArxivat,
                      icon: Icons.archive_rounded,
                      color: Colors.grey.shade700,
                    ),
                ],
              ),
              if (_explicacioEstats(llibre) != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _explicacioEstats(llibre)!,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ),
            ],
          ),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'editar') _obrirDetallLlibre(originalIndex);
            if (value == 'arxivar') _canviarArxiu(originalIndex, true);
            if (value == 'desarxivar') _canviarArxiu(originalIndex, false);
          },
          itemBuilder: (context) {
            return [
              const PopupMenuItem(value: 'editar', child: Text('Obrir')),
              if (!llibre.arxivat)
                const PopupMenuItem(value: 'arxivar', child: Text('Arxivar')),
              if (llibre.arxivat)
                const PopupMenuItem(
                  value: 'desarxivar',
                  child: Text('Traure de l’arxiu'),
                ),
            ];
          },
        ),
        onTap: () => _obrirDetallLlibre(originalIndex),
      ),
    );
  }

  Widget _resumItem(IconData icon, String value, String label) {
    return SizedBox(
      width: 140,
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF3F7D58)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final llibresValidats = _llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.validat)
        .length;

    final totalPagines = _llibres.fold<int>(0, (total, llibre) {
      if (llibre.validacio != LlibreValidacio.validat) {
        return total;
      }

      return total + llibre.pagines;
    });

    final indexosVisibles = _indexosVisibles();

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.passaportTitle),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: _tancarSessioAlumne,
            icon: const Icon(Icons.logout_rounded),
            tooltip: AppTexts.tancarSessio,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _carregant
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.auto_stories_rounded,
                        size: 76,
                        color: Color(0xFF3F7D58),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppTexts.passaportTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _usuariApp.isNotEmpty ? _usuariApp : widget.codiClasse,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF3F7D58),
                            ),
                      ),
                      if (_usuariApp.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Classe: ${widget.codiClasse}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 16),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Wrap(
                            alignment: WrapAlignment.spaceAround,
                            spacing: 12,
                            runSpacing: 16,
                            children: [
                              _resumItem(
                                Icons.menu_book_rounded,
                                '${_resumPunts?.validatedBooks ?? llibresValidats}',
                                'Llibres validats',
                              ),
                              _resumItem(
                                Icons.auto_stories_rounded,
                                '${_resumPunts?.validatedPages ?? totalPagines}',
                                'Pàgines validades',
                              ),
                              _resumItem(
                                Icons.stars_rounded,
                                '${_resumPunts?.puntsTotals ?? 0}',
                                'Punts lectors',
                              ),
                              _resumItem(
                                Icons.emoji_events_rounded,
                                '${_resumPunts?.completedChallenges ?? 0}',
                                'Reptes completats',
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_resumPunts case final summary?) ...[
                        const SizedBox(height: 12),
                        Card(
                          color: summary.rankingVisible
                              ? const Color(0xFFE3EFE5)
                              : null,
                          child: ListTile(
                            leading: const Icon(Icons.leaderboard_rounded),
                            title: Text(
                              summary.rankingVisible
                                  ? 'La meua posició'
                                  : 'Punts lectors',
                            ),
                            subtitle: Text(
                              summary.rankingVisible
                                  ? 'Posició ${summary.posicioClasse} de ${summary.totalClasse}\n'
                                        '${summary.puntsTotals} punts · '
                                        '${summary.posicioClasse == 1 ? 'Estàs en la primera posició' : 'A ${summary.pointsToNextPosition} punts de la posició següent'}'
                                  : '${summary.puntsTotals} punts\n'
                                        'La classificació no està visible en esta classe.',
                            ),
                            isThreeLine: true,
                            trailing: summary.rankingVisible
                                ? const Icon(Icons.chevron_right_rounded)
                                : null,
                            onTap: summary.rankingVisible
                                ? () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => RankingAlumnePage(
                                        effectiveSession:
                                            widget.effectiveSession,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      TextField(
                        decoration: const InputDecoration(
                          labelText: AppTexts.passaportBusqueda,
                          hintText: AppTexts.passaportHints,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _cerca = value;
                          });
                        },
                      ),

                      const SizedBox(height: 8),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(AppTexts.passaportMostrarArxivats),
                        subtitle: Text(
                          _mostrarArxivats
                              ? 'També estàs veient els llibres arxivats.'
                              : 'Els arxivats estan amagats, com els correus que ja no vols vore.',
                        ),
                        value: _mostrarArxivats,
                        onChanged: (value) {
                          setState(() {
                            _mostrarArxivats = value;
                          });
                        },
                      ),

                      const SizedBox(height: 8),

                      if (indexosVisibles.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              AppTexts.passaportSenseResultats,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        for (final vi in indexosVisibles) _buildLlibreCard(vi),

                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CatalegLlibresPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.library_books_rounded),
                        label: const Text(AppTexts.alumneCatalegGlobal),
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: _sincronitzarLectures,
                        icon: const Icon(Icons.sync_rounded),
                        label: const Text(AppTexts.sincronitzarLectures),
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: _obrirReptes,
                        icon: const Icon(Icons.emoji_events_rounded),
                        label: const Text(AppTexts.veureReptes),
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: _obrirRanking,
                        icon: const Icon(Icons.leaderboard_rounded),
                        label: const Text(AppTexts.laMeuaPosicio),
                      ),

                      const SizedBox(height: 12),

                      FilledButton.icon(
                        onPressed: _afegirLlibre,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(AppTexts.registrarLectura),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
