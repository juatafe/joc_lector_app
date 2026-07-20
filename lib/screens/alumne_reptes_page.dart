import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/repte_lector.dart';
import '../services/odoo_api_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../services/reptes_storage_service.dart';

class AlumneReptesPage extends StatefulWidget {
  const AlumneReptesPage({
    super.key,
    required this.codiClasse,
    required this.llibres,
    this.delegatedToken = '',
    this.delegatedStudentId = '',
  });

  final String codiClasse;
  final List<Llibre> llibres;
  final String delegatedToken;
  final String delegatedStudentId;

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

  Future<void> _carregarReptes() async {
    var reptes = <RepteLector>[];
    try {
      final state = await OdooBackendConfigService.carregar();
      final token = widget.delegatedToken.isNotEmpty
          ? widget.delegatedToken
          : state.alumneToken;
      final appUid = widget.delegatedStudentId.isNotEmpty
          ? widget.delegatedStudentId
          : state.appUid;
      if (token.isNotEmpty) {
        reptes = await OdooApiService().carregarReptesAlumne(
          token: token,
          appUid: appUid,
          codiClasse: widget.codiClasse,
        );
      }
    } catch (_) {
      reptes = const [];
    }

    if (reptes.isEmpty) {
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
    return Scaffold(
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: repte.bingoCaselles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final casella = repte.bingoCaselles[index];
        final completada = casella.completada;
        final llibres = casella.llibres
            .map((llibre) => llibre.titol)
            .where((titol) => titol.trim().isNotEmpty)
            .join(', ');

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: completada
                ? const Color(0xFFE3EFE5)
                : const Color(0xFFFFFCF4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: completada
                  ? const Color(0xFF2F7D4F)
                  : const Color(0xFFE1D8C5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                completada
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: completada
                    ? const Color(0xFF2F7D4F)
                    : const Color(0xFF9A8F7C),
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                casella.titol,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (llibres.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  llibres,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
