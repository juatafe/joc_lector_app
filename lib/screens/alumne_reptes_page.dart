import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/effective_student_session.dart';
import '../models/repte_lector.dart';
import '../presentation/bingo_condition_presenter.dart';
import '../services/odoo_api_service.dart';
import '../services/reptes_storage_service.dart';
import 'afegir_llibre_page.dart';

class AlumneReptesPage extends StatefulWidget {
  const AlumneReptesPage({
    super.key,
    required this.codiClasse,
    required this.llibres,
    this.delegatedToken = '',
    this.delegatedStudentId = '',
    this.onReadingAdded,
    this.effectiveSession,
  });

  final String codiClasse;
  final List<Llibre> llibres;
  final String delegatedToken;
  final String delegatedStudentId;
  final Future<void> Function(Llibre llibre)? onReadingAdded;
  final EffectiveStudentSession? effectiveSession;

  @override
  State<AlumneReptesPage> createState() => _AlumneReptesPageState();
}

class _AlumneReptesPageState extends State<AlumneReptesPage> {
  bool _carregant = true;
  List<RepteLector> _reptes = [];

  @override
  void initState() {
    super.initState();
    _carregarReptes();
  }

  Future<EffectiveStudentSession> _resolveEffectiveSession() {
    final explicit =
        widget.effectiveSession ??
        (widget.delegatedToken.isNotEmpty
            ? EffectiveStudentSession(
                token: widget.delegatedToken,
                studentId: widget.delegatedStudentId,
                origin: StudentSessionOrigin.teacherAssistance,
                institutional: true,
              )
            : null);
    return EffectiveStudentSession.resolve(delegatedSession: explicit);
  }

  Future<void> _carregarReptes() async {
    var reptes = <RepteLector>[];
    var serverConsultat = false;
    try {
      final session = await _resolveEffectiveSession();
      if (session.hasEffectiveStudentAccess) {
        serverConsultat = true;
        reptes = await OdooApiService().carregarReptesAlumne(
          token: session.token,
          appUid: session.studentId,
          codiClasse: widget.codiClasse,
        );
      }
    } catch (_) {
      reptes = const [];
    }

    if (!serverConsultat) {
      reptes = await ReptesStorageService.carregarReptesClasse(
        widget.codiClasse,
      );
    }

    if (!mounted) return;

    setState(() {
      _reptes = reptes.where((repte) => repte.actiu).toList();
      _carregant = false;
    });
  }

  int _progres(RepteLector repte) {
    if (repte.progres > 0) {
      return repte.progres;
    }

    if (repte.tipus == TipusRepte.bingo && repte.bingoCaselles.isNotEmpty) {
      return repte.bingoCaselles.where((casella) => casella.completada).length;
    }

    final validats = widget.llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.validat)
        .toList();

    switch (repte.tipus) {
      case TipusRepte.llibres:
      case TipusRepte.periode:
        return validats.length;
      case TipusRepte.pagines:
        return validats.fold<int>(0, (total, llibre) => total + llibre.pagines);
      case TipusRepte.ressenyes:
        return validats
            .where((llibre) => llibre.ressenya.trim().isNotEmpty)
            .length;
      default:
        return 0;
    }
  }

  IconData _icona(String tipus) {
    switch (tipus) {
      case TipusRepte.pagines:
        return Icons.auto_stories_rounded;
      case TipusRepte.ressenyes:
        return Icons.rate_review_rounded;
      case TipusRepte.periode:
        return Icons.calendar_month_rounded;
      case TipusRepte.llibres:
        return Icons.menu_book_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.reptesTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: _carregant
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 76,
                    color: Color(0xFF3F7D58),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppTexts.reptesTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppTexts.alumneReptesSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  if (_reptes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          AppTexts.alumneReptesBuits,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ..._reptes.map(_buildRepte),
                ],
              ),
      ),
    );
  }

  Widget _buildRepte(RepteLector repte) {
    final actual = _progres(repte);
    final objectiu = repte.objectiu;
    final percentatge = objectiu > 0
        ? (actual / objectiu).clamp(0.0, 1.0)
        : 0.0;
    final completat = objectiu > 0 && actual >= objectiu;
    final completatServidor = repte.completat || completat;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE3EFE5),
                  foregroundColor: const Color(0xFF2F7D4F),
                  child: Icon(_icona(repte.tipus)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repte.titol,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        TipusRepte.label(repte.tipus),
                        style: const TextStyle(color: Color(0xFF2F7D4F)),
                      ),
                    ],
                  ),
                ),
                if (completatServidor)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2F7D4F),
                  ),
              ],
            ),
            if (repte.descripcio.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(repte.descripcio),
            ],
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: percentatge,
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: const Color(0xFFE1E6DD),
              color: const Color(0xFF2F7D4F),
            ),
            const SizedBox(height: 8),
            Text(
              completatServidor
                  ? '${AppTexts.completat} $actual/$objectiu ${TipusRepte.labelObjectiu(repte.tipus)}'
                  : '$actual/$objectiu ${TipusRepte.labelObjectiu(repte.tipus)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (repte.punts > 0) ...[
              const SizedBox(height: 8),
              Text(
                '${repte.punts} punts',
                style: const TextStyle(
                  color: Color(0xFF2F7D4F),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            if (repte.tipus == TipusRepte.bingo &&
                repte.bingoCaselles.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildBingo(repte),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBingo(RepteLector repte) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 660 ? 660.0 : constraints.maxWidth;
        final ratio = width >= 540 ? 1.35 : 0.95;
        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: width,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: repte.bingoCaselles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: repte.bingoColumns.clamp(1, 5),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: ratio,
              ),
              itemBuilder: (context, index) {
                final casella = repte.bingoCaselles[index];
                final posicio = repte.bingoPosicio(index);
                final completada = casella.completada;
                final presentation = _statusPresentation(casella.estat);

                return Semantics(
                  button: true,
                  label:
                      'Fila ${posicio.fila}, columna ${posicio.columna}. '
                      '${BingoConditionPresenter.text(casella)}. '
                      'Estat ${presentation.$3.toLowerCase()}.',
                  child: ExcludeSemantics(
                    child: Material(
                      color: completada
                          ? const Color(0xFFE3EFE5)
                          : const Color(0xFFFFFCF4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: presentation.$2),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _obrirCasella(repte, casella),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                posicio.etiqueta,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: presentation.$2,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      presentation.$1,
                                      color: presentation.$2,
                                      size: 20,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      BingoConditionPresenter.text(casella),
                                      textAlign: TextAlign.center,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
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
            ),
          ),
        );
      },
    );
  }

  (IconData, Color, String) _statusPresentation(String status) {
    switch (status) {
      case 'completed':
        return (
          Icons.check_circle_rounded,
          const Color(0xFF2F7D4F),
          'Completada',
        );
      case 'in_review':
        return (
          Icons.schedule_rounded,
          const Color(0xFF9A6700),
          'Pendent de revisió',
        );
      case 'needs_changes':
        return (
          Icons.warning_amber_rounded,
          const Color(0xFFB45309),
          'Cal completar',
        );
      case 'rejected':
        return (
          Icons.error_outline_rounded,
          const Color(0xFFB42318),
          'No acceptada',
        );
      default:
        return (
          Icons.radio_button_unchecked_rounded,
          const Color(0xFF9A8F7C),
          'Pendent',
        );
    }
  }

  Future<void> _obrirCasella(
    RepteLector repte,
    BingoCasellaRepte casella,
  ) async {
    final status = _statusPresentation(casella.estat);
    final index = repte.bingoCaselles.indexOf(casella);
    final posicio = repte.bingoPosicio(index);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  posicio.titol,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  posicio.resum,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          BingoConditionPresenter.text(casella),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (casella.tipusCondicio == 'book' &&
                            casella.llibres.isNotEmpty &&
                            casella.llibres.first.autor.isNotEmpty)
                          Text(casella.llibres.first.autor),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(status.$1, color: status.$2),
                            const SizedBox(width: 8),
                            Flexible(child: Text(status.$3)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          casella.motiuEstat.isNotEmpty
                              ? casella.motiuEstat
                              : 'Esta casella es completarà quan una lectura compatible siga revisada i acceptada.',
                        ),
                        if (repte.bingoLinePoints > 0 ||
                            repte.bingoFullPoints > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            [
                              if (repte.bingoLinePoints > 0)
                                '${repte.bingoLinePoints} punts per línia',
                              if (repte.bingoFullPoints > 0)
                                '${repte.bingoFullPoints} punts pel cartó complet',
                            ].join(' · '),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (casella.lecturaVinculada case final reading?)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.menu_book_rounded),
                            title: Text('${reading['title'] ?? ''}'),
                            subtitle: Text(
                              '${reading['author'] ?? ''} · ${reading['validation_status'] ?? ''}',
                            ),
                          )
                        else
                          const Text('Encara no hi ha cap lectura vinculada.'),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: widget.onReadingAdded == null
                              ? null
                              : () => _afegirDesDeCasella(
                                  sheetContext,
                                  repte,
                                  casella,
                                ),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text(
                            'Registrar una lectura per a esta casella',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _mostrarCompatibles(sheetContext, repte, casella),
                          icon: const Icon(Icons.library_books_rounded),
                          label: Text(
                            'Triar entre les meues lectures (${casella.lecturesCompatibles.length})',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _afegirDesDeCasella(
    BuildContext sheetContext,
    RepteLector repte,
    BingoCasellaRepte casella,
  ) async {
    Navigator.of(sheetContext).pop();
    final book = casella.tipusCondicio == 'book' && casella.llibres.isNotEmpty
        ? casella.llibres.first
        : null;
    final llibre = await Navigator.of(context).push<Llibre>(
      MaterialPageRoute(
        builder: (_) => AfegirLlibrePage(
          cercaInicial: book?.titol ?? '',
          ajuda: 'Objectiu: ${BingoConditionPresenter.text(casella)}',
        ),
      ),
    );
    if (llibre == null || widget.onReadingAdded == null) return;
    await widget.onReadingAdded!(llibre);
    final session = await _resolveEffectiveSession();
    if (session.hasEffectiveStudentAccess) {
      final lectures = await OdooApiService().carregarPassaport(
        token: session.token,
        appUid: session.studentId,
      );
      final candidates = lectures.where(
        (item) =>
            (llibre.llibreId.isNotEmpty && item.llibreId == llibre.llibreId) ||
            (llibre.isbn.isNotEmpty && item.isbn == llibre.isbn) ||
            (item.titol.trim().toLowerCase() ==
                llibre.titol.trim().toLowerCase()),
      );
      if (candidates.isNotEmpty && candidates.first.serverId.isNotEmpty) {
        await OdooApiService().vincularLecturaCasella(
          token: session.token,
          appUid: session.studentId,
          repteId: repte.id,
          casellaId: casella.id,
          lecturaId: candidates.first.serverId,
        );
      }
    }
    await _carregarReptes();
  }

  Future<void> _mostrarCompatibles(
    BuildContext sheetContext,
    RepteLector repte,
    BingoCasellaRepte casella,
  ) async {
    await _carregarReptes();
    if (!mounted || !sheetContext.mounted) return;
    RepteLector? repteActual;
    for (final item in _reptes) {
      if (item.id == repte.id) repteActual = item;
    }
    BingoCasellaRepte? casellaActual;
    for (final item
        in repteActual?.bingoCaselles ?? const <BingoCasellaRepte>[]) {
      if (item.id == casella.id) casellaActual = item;
    }
    final compatibles = casellaActual?.lecturesCompatibles ?? const [];
    await showDialog<void>(
      context: sheetContext,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Lectures compatibles'),
        content: ResponsiveDialogBody(
          list: true,
          child: compatibles.isEmpty
              ? const Text(
                  'No tens cap lectura registrada que complisca esta casella.\nPots registrar-ne una ara.',
                )
              : ListView(
                  shrinkWrap: true,
                  children: compatibles.map((reading) {
                    final validation = '${reading['validation_status'] ?? ''}';
                    final label =
                        {
                          'acceptada': 'Acceptada',
                          'pendent': 'Pendent de validació',
                          'cal_completar': 'Cal completar',
                        }[validation] ??
                        validation;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${reading['title'] ?? ''}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              [
                                '${reading['author'] ?? ''}',
                                '${reading['language'] ?? ''}',
                                label,
                                if (reading['linked_elsewhere'] == true)
                                  'Vinculada a una altra casella',
                              ].where((text) => text.isNotEmpty).join(' · '),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            FilledButton(
                              onPressed: reading['linked_elsewhere'] == true
                                  ? null
                                  : () => _vincularLectura(
                                      dialogContext,
                                      sheetContext,
                                      repte,
                                      casella,
                                      '${reading['id'] ?? ''}',
                                    ),
                              child: const Text('Vincular a esta casella'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          if (compatibles.isEmpty && widget.onReadingAdded != null)
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _afegirDesDeCasella(sheetContext, repte, casella);
              },
              child: const Text('Registrar una lectura'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tancar'),
          ),
        ],
      ),
    );
  }

  Future<void> _vincularLectura(
    BuildContext dialogContext,
    BuildContext sheetContext,
    RepteLector repte,
    BingoCasellaRepte casella,
    String lecturaId,
  ) async {
    final session = await _resolveEffectiveSession();
    if (!session.hasEffectiveStudentAccess) return;
    await OdooApiService().vincularLecturaCasella(
      token: session.token,
      appUid: session.studentId,
      repteId: repte.id,
      casellaId: casella.id,
      lecturaId: lecturaId,
    );
    if (dialogContext.mounted) Navigator.of(dialogContext).pop();
    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
    await _carregarReptes();
  }
}
