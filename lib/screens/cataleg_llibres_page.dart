import 'dart:async';

import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../models/resultat_llibre_public.dart';
import '../services/cataleg_llibres_service.dart';
import '../services/passaport_personal_storage_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';
import 'editar_llibre_cataleg_page.dart';
import 'fitxa_llibre_page.dart';

class CatalegLlibresPage extends StatefulWidget {
  const CatalegLlibresPage({super.key, this.classe});

  final ClasseLectora? classe;

  @override
  State<CatalegLlibresPage> createState() => _CatalegLlibresPageState();
}

class _CatalegLlibresPageState extends State<CatalegLlibresPage> {
  static const _paginaSize = 8;

  bool _carregant = true;
  String _cerca = '';
  List<_LlibreCatalegInfo> _llibres = [];
  Set<String> _passaportIds = {};
  Set<String> _passaportTitolAutor = {};
  List<ResultatLlibrePublic> _resultatsExterns = [];
  bool _cercantExtern = false;
  String _errorExtern = '';
  Timer? _debounceTimer;
  int _paginaActual = 1;

  @override
  void initState() {
    super.initState();
    _carregarCataleg();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _carregarCataleg() async {
    setState(() {
      _carregant = true;
    });

    List<LlibreCataleg> cataleg;
    try {
      cataleg = await CatalegLlibresService.sincronitzarCatalegOdoo();
    } catch (_) {
      cataleg = await CatalegLlibresService.carregarCataleg();
    }
    final lecturesValidades = widget.classe == null
        ? await CatalegLlibresService.carregarLecturesValidadesGlobals()
        : await CatalegLlibresService.carregarLecturesValidadesClasse(
            widget.classe!,
          );
    final passaport = await PassaportPersonalStorageService.carregarLlibres();

    final passaportIds = <String>{};
    final passaportTitolAutor = <String>{};

    for (final lectura in passaport) {
      if (lectura.llibreId.trim().isNotEmpty) {
        passaportIds.add(lectura.llibreId.trim());
      }

      passaportTitolAutor.add(
        '${CatalegLlibresService.normalitzarText(lectura.titol)}|'
        '${CatalegLlibresService.normalitzarText(lectura.autor)}',
      );
    }

    final infos = cataleg.map((llibre) {
      final lectures = lecturesValidades
          .where(
            (lectura) => CatalegLlibresService.lecturaCorresponALlibre(
              lectura: lectura,
              llibre: llibre,
            ),
          )
          .toList();

      return _LlibreCatalegInfo(llibre: llibre, lecturesValidades: lectures);
    }).toList();

    infos.sort((a, b) {
      final ressenyes = b.totalRessenyes.compareTo(a.totalRessenyes);

      if (ressenyes != 0) {
        return ressenyes;
      }

      return a.llibre.titol.compareTo(b.llibre.titol);
    });

    if (!mounted) return;

    setState(() {
      _llibres = infos;
      _passaportIds = passaportIds;
      _passaportTitolAutor = passaportTitolAutor;
      _carregant = false;
    });
  }

  bool _teAlPassaport(_LlibreCatalegInfo info) {
    if (_passaportIds.contains(info.llibre.id)) {
      return true;
    }

    final clau =
        '${CatalegLlibresService.normalitzarText(info.llibre.titol)}|${CatalegLlibresService.normalitzarText(info.llibre.autor)}';

    return _passaportTitolAutor.contains(clau);
  }

  bool _coincideix(_LlibreCatalegInfo info) {
    final query = CatalegLlibresService.normalitzarText(_cerca);

    if (query.isEmpty) {
      return _coincideixFiltre(info);
    }

    final text = CatalegLlibresService.normalitzarText(
      [
        info.llibre.titol,
        info.llibre.subtitol,
        info.llibre.autor,
        info.llibre.editorial,
        info.llibre.isbn,
        info.llibre.idioma,
        info.llibre.etiquetes.join(' '),
      ].join(' '),
    );

    return text.contains(query) && _coincideixFiltre(info);
  }

  bool _coincideixFiltre(_LlibreCatalegInfo info) {
    if (info.llibre.pendentRevisio) return false;
    if (!info.llibre.actiu) return false;
    return true;
  }

  Future<void> _obrirFitxa(_LlibreCatalegInfo info) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            FitxaLlibrePage(classe: widget.classe, llibre: info.llibre),
      ),
    );

    _carregarCataleg();
  }

  void _obrirPrimerLlibre() {
    if (_llibres.isEmpty) return;
    _obrirFitxa(_llibres.first);
  }

  void _mostrarLlistat(String titol, List<String> items) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titol),
        content: items.isEmpty
            ? const Text('No hi ha cap element.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) => ListTile(
                    leading: const Icon(Icons.menu_book_rounded, size: 20),
                    title: Text(items[index]),
                    dense: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      if (index < _llibres.length) {
                        _obrirFitxa(_llibres[index]);
                      }
                    },
                  ),
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppTexts.cancelar),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarLlibre(LlibreCataleg llibre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar llibre del catàleg?'),
        content: Text('Vols eliminar "${llibre.titol}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppTexts.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final eliminat = await CatalegLlibresService.eliminarLlibre(llibre.id);

    if (!mounted) return;

    if (eliminat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Llibre eliminat del catàleg.')),
      );
      await _carregarCataleg();
    }
  }

  Future<void> _afegirLlibre() async {
    final canviat = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EditarLlibreCatalegPage()),
    );

    if (canviat == true) {
      await _carregarCataleg();
    }
  }

  Future<void> _cercarExtern(String text) async {
    _debounceTimer?.cancel();

    if (text.trim().length < 2) {
      if (!mounted) return;
      setState(() {
        _resultatsExterns = [];
        _cercantExtern = false;
        _errorExtern = '';
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      setState(() {
        _cercantExtern = true;
        _errorExtern = '';
      });

      try {
        final resultats = await CatalegLlibresService.buscarExtern(text);
        if (!mounted) return;
        setState(() {
          _resultatsExterns = resultats;
          _cercantExtern = false;
          if (resultats.isEmpty) {
            _errorExtern = 'No s\'han trobat resultats en fonts públiques.';
          }
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _resultatsExterns = [];
          _cercantExtern = false;
          _errorExtern = 'Error consultant fonts públiques.';
        });
      }
    });
  }

  Future<void> _afegirExtern(LlibreCataleg extern) async {
    if (!mounted) return;

    setState(() {
      _cerca = '';
      _resultatsExterns = [];
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FitxaLlibrePage(
          classe: widget.classe,
          llibre: extern,
          externNoGuardat: true,
        ),
      ),
    );

    _carregarCataleg();
  }

  Future<void> _voreEdicions(ResultatLlibrePublic resultat) async {
    final seleccionada = await showModalBottomSheet<LlibreCataleg>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: 0.82,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  'Edicions disponibles',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: resultat.edicions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final edicio = resultat.edicions[index];
                    final detalls = [
                      edicio.editorial,
                      edicio.anyPublicacio,
                      ResultatLlibrePublic.etiquetaIdioma(edicio.idioma),
                      if (edicio.isbn.isNotEmpty) 'ISBN ${edicio.isbn}',
                      edicio.creatPer,
                    ].where((text) => text.trim().isNotEmpty).join(' · ');
                    return Card(
                      child: ListTile(
                        title: Text(
                          edicio.titol,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          detalls,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: FilledButton(
                          onPressed: () => Navigator.pop(context, edicio),
                          child: const Text('Seleccionar'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (seleccionada != null) await _afegirExtern(seleccionada);
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _llibres.where(_coincideix).toList();
    final visiblesPaginats = visibles
        .take(_paginaActual * _paginaSize)
        .toList();
    final hiHaMes = visibles.length > visiblesPaginats.length;
    final totalRessenyes = _llibres.fold<int>(
      0,
      (total, info) => total + info.totalRessenyes,
    );
    final totalValoracions = _llibres.fold<int>(
      0,
      (total, info) => total + info.sumaValoracions,
    );
    final valoracioMitjana = totalRessenyes == 0
        ? 0.0
        : totalValoracions / totalRessenyes;

    return JocPage(
      title: AppTexts.catalegTitle,
      actions: [
        IconButton(
          onPressed: _carregarCataleg,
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
                  icon: Icons.library_books_rounded,
                  title: AppTexts.catalegTitle,
                  subtitle: widget.classe?.nom ?? 'Catàleg global',
                  compact: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.menu_book_rounded,
                        title: '${_llibres.length}',
                        subtitle: AppTexts.catalegLlibres,
                        onTap: _llibres.isNotEmpty
                            ? () => _mostrarLlistat(
                                'Llibres al catàleg',
                                _llibres.map((e) => e.llibre.titol).toList(),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.verified_rounded,
                        title:
                            '${_llibres.fold<int>(0, (total, info) => total + info.totalLecturesAcceptades)}',
                        subtitle: AppTexts.catalegLecturesAcceptades,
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
                        title: '$totalRessenyes',
                        subtitle: AppTexts.catalegRessenyesRevisades,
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
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: AppTexts.catalegBuscar,
                    hintText: AppTexts.catalegBuscarHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _cerca = value;
                      _resultatsExterns = [];
                      _errorExtern = '';
                      _paginaActual = 1;
                    });
                    _cercarExtern(value);
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: _afegirLlibre,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(AppTexts.catalegAfegirLlibre),
                  ),
                ),
                const SizedBox(height: 12),
                if (visibles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            'No hem trobat este llibre al catàleg.',
                            textAlign: TextAlign.center,
                          ),
                          if (_resultatsExterns.isNotEmpty)
                            const Text(
                              'Pots afegir-lo des de les fonts públiques.',
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                  )
                else
                  ...visiblesPaginats.map(
                    (info) => Card(
                      color: JocColors.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: JocColors.green.withValues(alpha: 0.20),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: JocColors.green.withValues(
                            alpha: 0.14,
                          ),
                          foregroundColor: JocColors.green,
                          child: const Icon(Icons.menu_book_rounded),
                        ),
                        title: Text(
                          info.llibre.titol,
                          style: const TextStyle(
                            color: JocColors.darkGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                info.llibre.pagines > 0
                                    ? '${info.llibre.autor} · ${info.llibre.pagines} pàgines'
                                    : info.llibre.autor,
                              ),
                              if (info.llibre.editorial.trim().isNotEmpty)
                                Text(
                                  '${AppTexts.catalegEditorialLabel}: ${info.llibre.editorial}',
                                ),
                              if (info.llibre.isbn.trim().isNotEmpty)
                                Text(
                                  '${AppTexts.catalegIsbnLabel}: ${info.llibre.isbn}',
                                ),
                              Text(
                                '${AppTexts.catalegValoracio}: ${info.valoracioText}',
                              ),
                              Text(
                                '${AppTexts.catalegLecturesAcceptades}: ${info.totalLecturesAcceptades} · '
                                '${AppTexts.catalegRessenyesRevisades}: ${info.totalRessenyes}',
                              ),
                              if (info.llibre.etiquetes.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: info.llibre.etiquetes
                                        .take(4)
                                        .map(
                                          (etiqueta) => Chip(
                                            visualDensity:
                                                VisualDensity.compact,
                                            label: Text(etiqueta),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 6,
                                  children: [
                                    if (info.llibre.pendentRevisio)
                                      const Chip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(
                                          AppTexts.catalegPendentRevisio,
                                        ),
                                      ),
                                    if (!info.llibre.actiu)
                                      const Chip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(AppTexts.catalegInactiu),
                                      ),
                                    Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text(
                                        _teAlPassaport(info)
                                            ? AppTexts.catalegAlMeuPassaport
                                            : AppTexts.catalegNoAlPassaport,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        isThreeLine: false,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'eliminar') {
                              _eliminarLlibre(info.llibre);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'eliminar',
                              child: Text('Eliminar del catàleg'),
                            ),
                          ],
                        ),
                        onTap: () => _obrirFitxa(info),
                      ),
                    ),
                  ),
                if (hiHaMes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _paginaActual++;
                          });
                        },
                        icon: const Icon(Icons.expand_more_rounded),
                        label: Text(
                          'Carregar més (${visibles.length - visiblesPaginats.length} restants)',
                        ),
                      ),
                    ),
                  ),
                if (_cercantExtern) ...[
                  const SizedBox(height: 16),
                  const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Cercant en fonts públiques...',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (!_cercantExtern &&
                    _resultatsExterns.isEmpty &&
                    _errorExtern.isNotEmpty &&
                    _cerca.trim().length >= 2) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      _errorExtern,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                if (!_cercantExtern && _resultatsExterns.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.language_rounded,
                          size: 18,
                          color: JocColors.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Resultats en fonts públiques (${_resultatsExterns.length})',
                          style: TextStyle(
                            color: JocColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_resultatsExterns.any(
                    (resultat) => resultat.coincidenciaPrincipal,
                  ))
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Coincidències principals',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ..._resultatsExterns
                      .where((resultat) => resultat.coincidenciaPrincipal)
                      .take(6)
                      .map(
                        (resultat) => _TargetaResultatPublic(
                          resultat: resultat,
                          onAfegir: () => _afegirExtern(resultat.millorEdicio),
                          onVoreEdicions: resultat.totalEdicions > 1
                              ? () => _voreEdicions(resultat)
                              : null,
                        ),
                      ),
                  if (_resultatsExterns.any(
                    (resultat) => !resultat.coincidenciaPrincipal,
                  ))
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: const Text('Altres llibres relacionats'),
                      children: _resultatsExterns
                          .where((resultat) => !resultat.coincidenciaPrincipal)
                          .take(6)
                          .map(
                            (resultat) => _TargetaResultatPublic(
                              resultat: resultat,
                              onAfegir: () =>
                                  _afegirExtern(resultat.millorEdicio),
                              onVoreEdicions: resultat.totalEdicions > 1
                                  ? () => _voreEdicions(resultat)
                                  : null,
                            ),
                          )
                          .toList(),
                    ),
                ],
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _TargetaResultatPublic extends StatelessWidget {
  const _TargetaResultatPublic({
    required this.resultat,
    required this.onAfegir,
    this.onVoreEdicions,
  });

  final ResultatLlibrePublic resultat;
  final VoidCallback onAfegir;
  final VoidCallback? onVoreEdicions;

  void _ampliarPortada(BuildContext context, LlibreCataleg llibre) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Image.network(
                    llibre.portadaUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Text('No s’ha pogut carregar la portada.'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  llibre.titol,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tancar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final llibre = resultat.millorEdicio;
    final bibliografia = [
      llibre.editorial,
      llibre.anyPublicacio,
      ResultatLlibrePublic.etiquetaIdioma(llibre.idioma),
      if (llibre.isbn.isNotEmpty) 'ISBN ${llibre.isbn}',
    ].where((text) => text.trim().isNotEmpty).join(' · ');
    final fonts = resultat.fonts.isEmpty
        ? llibre.creatPer
        : resultat.fonts.join(', ');

    return Card(
      color: JocColors.card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: JocColors.green.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (llibre.portadaUrl.isNotEmpty)
              Tooltip(
                message: 'Ampliar portada',
                child: InkWell(
                  onTap: () => _ampliarPortada(context, llibre),
                  borderRadius: BorderRadius.circular(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      llibre.portadaUrl,
                      width: 54,
                      height: 78,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(
                width: 54,
                height: 78,
                child: Icon(Icons.menu_book_rounded),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    llibre.titol,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: JocColors.darkGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (llibre.autor.isNotEmpty)
                    Text(
                      llibre.autor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (resultat.totalEdicions > 1)
                    Text('${resultat.totalEdicions} edicions disponibles'),
                  if (bibliografia.isNotEmpty)
                    Text(
                      bibliografia,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (fonts.isNotEmpty)
                    Text(
                      'Font: $fonts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      FilledButton.icon(
                        onPressed: onAfegir,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Afegir al catàleg'),
                      ),
                      if (onVoreEdicions != null)
                        TextButton(
                          onPressed: onVoreEdicions,
                          child: const Text('Vore edicions'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LlibreCatalegInfo {
  const _LlibreCatalegInfo({
    required this.llibre,
    required this.lecturesValidades,
  });

  final LlibreCataleg llibre;
  final List<Llibre> lecturesValidades;

  List<Llibre> get ressenyes => lecturesValidades
      .where((lectura) => lectura.ressenya.trim().isNotEmpty)
      .toList();

  int get totalLecturesAcceptades => lecturesValidades.length;

  int get totalRessenyes {
    final locals = ressenyes.length;
    return locals > llibre.totalRessenyes ? locals : llibre.totalRessenyes;
  }

  int get sumaValoracions {
    final sumaLocal = ressenyes.fold<int>(
      0,
      (total, lectura) => total + lectura.valoracio,
    );

    return sumaLocal > llibre.sumaValoracions
        ? sumaLocal
        : llibre.sumaValoracions;
  }

  double get valoracioMitjana {
    final valorades = ressenyes.where((lectura) => lectura.valoracio > 0);

    if (valorades.isEmpty) {
      return 0;
    }

    final suma = valorades.fold<int>(
      0,
      (total, lectura) => total + lectura.valoracio,
    );

    return suma / valorades.length;
  }

  String get valoracioText {
    if (valoracioMitjana == 0) {
      return AppTexts.catalegSenseValoracio;
    }

    return valoracioMitjana.toStringAsFixed(1);
  }
}
