import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../services/alumne_context_service.dart';
import '../services/cataleg_llibres_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../services/odoo_sync_service.dart';
import '../services/passaport_personal_storage_service.dart';
import '../services/seguiment_llibres_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';
import 'editar_llibre_cataleg_page.dart';
import 'passaport_page.dart';

class FitxaLlibrePage extends StatefulWidget {
  const FitxaLlibrePage({
    super.key,
    this.classe,
    required this.llibre,
    this.externNoGuardat = false,
  });

  final ClasseLectora? classe;
  final LlibreCataleg llibre;
  final bool externNoGuardat;

  @override
  State<FitxaLlibrePage> createState() => _FitxaLlibrePageState();
}

class _FitxaLlibrePageState extends State<FitxaLlibrePage> {
  bool _carregant = true;
  bool _seguit = false;
  bool _teAlPassaport = false;
  bool _teSessioClasseActiva = false;
  bool _guardatAlCataleg = false;
  String _codiClasseSessio = '';
  String _codiAccesActiu = '';
  Llibre? _lecturaPassaport;
  List<Llibre> _lecturesValidades = [];
  late LlibreCataleg _llibre;

  @override
  void initState() {
    super.initState();
    _llibre = widget.llibre;
    _carregarFitxa();
  }

  Future<void> _carregarFitxa() async {
    setState(() {
      _carregant = true;
    });

    final lectures = widget.classe == null
        ? await CatalegLlibresService.carregarLecturesValidadesGlobals()
        : await CatalegLlibresService.carregarLecturesValidadesClasse(
            widget.classe!,
          );
    final seguit = await SeguimentLlibresService.estaSeguit(_llibre.id);
    final cataleg = await CatalegLlibresService.carregarCataleg();
    final state = await OdooBackendConfigService.carregar();
    final contextLocal = await AlumneContextService.carregarContext();
    final passaport = await PassaportPersonalStorageService.carregarLlibres();
    final index = cataleg.indexWhere((item) => item.id == _llibre.id);
    final llibreActual = index == -1 ? _llibre : cataleg[index];

    final lecturesLlibre = lectures
        .where(
          (lectura) => CatalegLlibresService.lecturaCorresponALlibre(
            lectura: lectura,
            llibre: llibreActual,
          ),
        )
        .toList();

    Llibre? lecturaPassaport;

    for (final lectura in passaport) {
      if (CatalegLlibresService.lecturaCorresponALlibre(
        lectura: lectura,
        llibre: llibreActual,
      )) {
        lecturaPassaport = lectura;
        break;
      }
    }

    final codiClasseActiu = state.codiClasseActual.isNotEmpty
        ? state.codiClasseActual
        : contextLocal.codiClasse;
    final codiAccesActiu = contextLocal.codiAcces.isNotEmpty
        ? contextLocal.codiAcces
        : codiClasseActiu;

    if (!mounted) return;

    setState(() {
      _llibre = llibreActual;
      _lecturesValidades = lecturesLlibre;
      _seguit = seguit;
      _lecturaPassaport = lecturaPassaport;
      _teAlPassaport = lecturaPassaport != null;
      _teSessioClasseActiva =
          state.alumneToken.isNotEmpty &&
          state.appUid.isNotEmpty &&
          state.codiClasseActual.isNotEmpty;
      _codiClasseSessio = codiClasseActiu;
      _codiAccesActiu = codiAccesActiu;
      _carregant = false;
    });
  }

  Future<void> _afegirAlPassaport() async {
    final passaport = await PassaportPersonalStorageService.carregarLlibres();

    for (final lectura in passaport) {
      if (CatalegLlibresService.lecturaCorresponALlibre(
        lectura: lectura,
        llibre: _llibre,
      )) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.fitxaJaAlPassaport)),
        );

        await _carregarFitxa();
        return;
      }
    }

    if (!_teSessioClasseActiva) {
      if (!mounted) return;

      final result = await showDialog<String>(
        context: context,
        builder: (context) => _CodiClasseDialog(),
      );

      if (result == null || result.isEmpty) return;

      await _entrarAmbCodiILlegir(result);
      return;
    }

    final ara = DateTime.now().toIso8601String();
    final codiClasse = _codiClasseSessio;
    final codiAcces = _codiAccesActiu.isNotEmpty ? _codiAccesActiu : codiClasse;

    final lecturaNova = Llibre(
      llibreId: _llibre.id,
      titol: _llibre.titol,
      autor: _llibre.autor,
      pagines: _llibre.pagines,
      isbn: _llibre.isbn,
      editorial: _llibre.editorial,
      portadaUrl: _llibre.portadaUrl,
      portadaLocalPath: _llibre.portadaLocalPath,
      estat: LlibreEstat.perLlegir,
      validacio: LlibreValidacio.noEnviat,
      codiClasse: codiClasse,
      codiAcces: codiAcces,
      dataAfegit: ara,
      dataActualitzacio: ara,
      syncStatus: LlibreSyncStatus.pendent,
    );

    final fusionat = PassaportPersonalStorageService.fusionar(
      base: passaport,
      entrants: [lecturaNova],
    );

    await PassaportPersonalStorageService.guardarLlibres(fusionat);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.fitxaLlibreAfegitPassaport)),
    );

    await _carregarFitxa();
  }

  Future<void> _entrarAmbCodiILlegir(String codiAlumne) async {
    setState(() {
      _carregant = true;
    });

    try {
      final sync = OdooSyncService();
      final teBackend = await sync.teBackendConfigurat();

      if (!teBackend) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.codiLecturaNoTrobat)),
        );
        return;
      }

      final resultatOdoo = await sync.buscarAlumnePerCodi(
        codiAlumne,
        privacyAccepted: true,
        privacyVersion: '',
      );

      if (resultatOdoo == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.codiLecturaNoTrobat)),
        );
        return;
      }

      await AlumneContextService.guardarContext(
        codiClasse: resultatOdoo.classe.codi,
        codiAcces: resultatOdoo.alumne.codiAcces,
      );

      if (!mounted) return;

      await _carregarFitxa();

      if (!_teSessioClasseActiva) return;

      await _afegirAlPassaport();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.codiLecturaNoTrobat)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregant = false;
        });
      }
    }
  }

  Future<void> _obrirPassaport() async {
    final codiClasse = _codiClasseSessio.isNotEmpty
        ? _codiClasseSessio
        : 'PASSAPORT_LOCAL';
    final codiAcces = _codiAccesActiu.isNotEmpty ? _codiAccesActiu : codiClasse;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PassaportPage(codiClasse: codiClasse, codiAcces: codiAcces),
      ),
    );

    await _carregarFitxa();
  }

  Future<void> _alternarSeguiment() async {
    final seguit = await SeguimentLlibresService.alternarSeguiment(_llibre.id);

    if (!mounted) return;

    setState(() {
      _seguit = seguit;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          seguit ? AppTexts.seguimentActivat : AppTexts.seguimentDesactivat,
        ),
      ),
    );
  }

  Future<void> _guardarAlCataleg() async {
    if (_guardatAlCataleg) return;

    final existent = _llibre.isbn.isNotEmpty
        ? await CatalegLlibresService.buscarPerIsbn(_llibre.isbn)
        : null;
    final llibreAGuardar = existent ?? _llibre;
    await CatalegLlibresService.afegirLlibre(
      llibreAGuardar.copyWith(pendentRevisio: true),
    );

    if (!mounted) return;

    setState(() {
      _guardatAlCataleg = true;
      _llibre = llibreAGuardar;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.catalegLlibreGuardat)),
    );

    await _carregarFitxa();
  }

  Future<void> _editarLlibre() async {
    final canviat = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditarLlibreCatalegPage(llibre: _llibre),
      ),
    );

    if (canviat == true) {
      await _carregarFitxa();
    }
  }

  String _origenAnonim(Llibre lectura) {
    if (lectura.codiClasse.isNotEmpty) {
      if (widget.classe != null) {
        return '${widget.classe!.curs} · ${lectura.codiClasse}';
      }

      return lectura.codiClasse;
    }

    return widget.classe?.curs ?? 'Catàleg global';
  }

  @override
  Widget build(BuildContext context) {
    final ressenyes = _lecturesValidades
        .where((lectura) => lectura.ressenya.trim().isNotEmpty)
        .toList();
    final valorades = ressenyes.where((lectura) => lectura.valoracio > 0);
    final sumaValoracions = valorades.fold<int>(
      0,
      (total, lectura) => total + lectura.valoracio,
    );
    final valoracioMitjana = valorades.isEmpty
        ? 0.0
        : sumaValoracions / valorades.length;

    return JocPage(
      title: AppTexts.fitxaLlibreTitle,
      actions: [
        IconButton(
          onPressed: _editarLlibre,
          icon: const Icon(Icons.edit_rounded),
          tooltip: AppTexts.catalegEditarLlibre,
        ),
        IconButton(
          onPressed: _carregarFitxa,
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
                  icon: Icons.menu_book_rounded,
                  title: _llibre.titol,
                  subtitle: _llibre.autor,
                  compact: true,
                ),
                if (_llibre.pendentRevisio)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(AppTexts.catalegPendentRevisio),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.description_rounded,
                        title: '${_llibre.pagines}',
                        subtitle: AppTexts.paginesLabel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.star_rounded,
                        title: valoracioMitjana == 0
                            ? AppTexts.catalegSenseValoracio
                            : valoracioMitjana.toStringAsFixed(1),
                        subtitle: AppTexts.catalegValoracioMitjana,
                        color: JocColors.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.rate_review_rounded,
                        title: '${ressenyes.length}',
                        subtitle: AppTexts.catalegRessenyesRevisades,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.verified_rounded,
                        title: '${_lecturesValidades.length}',
                        subtitle: AppTexts.catalegLecturesAcceptades,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _teAlPassaport
                      ? _obrirPassaport
                      : _afegirAlPassaport,
                  icon: Icon(
                    _teAlPassaport
                        ? Icons.auto_stories_rounded
                        : Icons.playlist_add_check_rounded,
                  ),
                  label: Text(
                    _teAlPassaport
                        ? (_lecturaPassaport?.estat == LlibreEstat.llegint
                              ? AppTexts.fitxaContinuarLectura
                              : AppTexts.fitxaVeurePassaport)
                        : AppTexts.fitxaRegistrarLlecturaSenseSessio,
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.externNoGuardat && !_guardatAlCataleg)
                  OutlinedButton.icon(
                    onPressed: _guardarAlCataleg,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(AppTexts.catalegAfegirLlibre),
                  ),
                if (widget.externNoGuardat && !_guardatAlCataleg)
                  const SizedBox(height: 8),
                if (_llibre.pendentRevisio)
                  OutlinedButton.icon(
                    onPressed: _editarLlibre,
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text(AppTexts.catalegEditarLlibre),
                  ),
                if (_llibre.pendentRevisio) const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _alternarSeguiment,
                  icon: Icon(
                    _seguit
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                  ),
                  label: Text(
                    _seguit
                        ? AppTexts.deixarDeSeguirLlibre
                        : AppTexts.seguirLlibre,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  AppTexts.fitxaRessenyes,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: JocColors.darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (ressenyes.isEmpty)
                  const Card(
                    color: JocColors.card,
                    elevation: 0,
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(AppTexts.fitxaSenseRessenyes),
                    ),
                  )
                else
                  ...ressenyes.map(
                    (lectura) => Card(
                      color: JocColors.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: JocColors.green.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (lectura.valoracio > 0)
                              Text(
                                '★ ${lectura.valoracio}',
                                style: const TextStyle(
                                  color: JocColors.warning,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            if (lectura.valoracio > 0)
                              const SizedBox(height: 8),
                            Text(
                              '“${lectura.ressenya.trim()}”',
                              style: const TextStyle(
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _origenAnonim(lectura),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _CodiClasseDialog extends StatefulWidget {
  @override
  State<_CodiClasseDialog> createState() => _CodiClasseDialogState();
}

class _CodiClasseDialogState extends State<_CodiClasseDialog> {
  final _controller = TextEditingController();
  bool _validant = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppTexts.fitxaDialogCodiTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(AppTexts.fitxAvisClasseNecessaria),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            enabled: !_validant,
            decoration: const InputDecoration(
              hintText: AppTexts.fitxaDialogCodiHint,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.tag_rounded),
            ),
            onSubmitted: (_) => _entrar(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _validant ? null : () => Navigator.of(context).pop(),
          child: const Text(AppTexts.cancelar),
        ),
        FilledButton.icon(
          onPressed: _validant ? null : _entrar,
          icon: _validant
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.login_rounded),
          label: const Text(AppTexts.fitxaDialogEntrar),
        ),
      ],
    );
  }

  Future<void> _entrar() async {
    final codi = _controller.text.trim();
    if (codi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.campObligatori)),
      );
      return;
    }

    setState(() {
      _validant = true;
    });

    Navigator.of(context).pop(codi);
  }
}
