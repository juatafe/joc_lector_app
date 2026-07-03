import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../services/cataleg_llibres_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';
import 'fitxa_llibre_page.dart';

class TopLecturesPage extends StatefulWidget {
  const TopLecturesPage({super.key});

  @override
  State<TopLecturesPage> createState() => _TopLecturesPageState();
}

class _TopLecturesPageState extends State<TopLecturesPage> {
  bool _carregant = true;
  List<_TopLecturaInfo> _top = [];

  @override
  void initState() {
    super.initState();
    _carregarTop();
  }

  Future<void> _carregarTop() async {
    setState(() {
      _carregant = true;
    });

    final cataleg = await CatalegLlibresService.carregarCataleg();
    final lectures =
        await CatalegLlibresService.carregarLecturesValidadesGlobals();
    final perClau = <String, _TopLecturaBuilder>{};

    for (final llibre in cataleg) {
      final clau = _clau(llibre.titol, llibre.autor);
      perClau[clau] = _TopLecturaBuilder(llibre);
    }

    for (final lectura in lectures) {
      final clau = _clau(lectura.titol, lectura.autor);
      final builder = perClau.putIfAbsent(
        clau,
        () => _TopLecturaBuilder(
          LlibreCataleg(
            id: lectura.llibreId.trim().isNotEmpty
                ? lectura.llibreId.trim()
                : 'lectura_${perClau.length + 1}',
            titol: lectura.titol,
            autor: lectura.autor,
            pagines: lectura.pagines,
            isbn: lectura.isbn,
            editorial: lectura.editorial,
            portadaUrl: lectura.portadaUrl,
            portadaLocalPath: lectura.portadaLocalPath,
          ),
        ),
      );

      builder.lectures.add(lectura);
    }

    final top =
        perClau.values
            .map((builder) => builder.build())
            .where((info) => info.lectures > 0 || info.ressenyes > 0)
            .toList()
          ..sort((a, b) {
            final lecturesCompare = b.lectures.compareTo(a.lectures);
            if (lecturesCompare != 0) return lecturesCompare;

            final ressenyesCompare = b.ressenyes.compareTo(a.ressenyes);
            if (ressenyesCompare != 0) return ressenyesCompare;

            final valoracioCompare = b.valoracio.compareTo(a.valoracio);
            if (valoracioCompare != 0) return valoracioCompare;

            return a.llibre.titol.compareTo(b.llibre.titol);
          });

    if (!mounted) return;

    setState(() {
      _top = top;
      _carregant = false;
    });
  }

  String _clau(String titol, String autor) {
    return '${CatalegLlibresService.normalitzarText(titol)}|'
        '${CatalegLlibresService.normalitzarText(autor)}';
  }

  Future<void> _obrirFitxa(_TopLecturaInfo info) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FitxaLlibrePage(llibre: info.llibre)),
    );

    _carregarTop();
  }

  @override
  Widget build(BuildContext context) {
    final ambLectures = _top.where((info) => info.lectures > 0).length;
    final totalLectures = _top.fold<int>(
      0,
      (total, info) => total + info.lectures,
    );

    return JocPage(
      title: AppTexts.topLectures,
      actions: [
        IconButton(
          onPressed: _carregarTop,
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
                  icon: Icons.leaderboard_rounded,
                  title: AppTexts.topLectures,
                  subtitle: AppTexts.topLecturesSub,
                  compact: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.menu_book_rounded,
                        title: '$ambLectures',
                        subtitle: AppTexts.topLecturesLlibres,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JocStatCard(
                        icon: Icons.verified_rounded,
                        title: '$totalLectures',
                        subtitle: AppTexts.topLecturesLectures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_top.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(
                      child: Text(
                        AppTexts.topLecturesBuit,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ..._top.asMap().entries.map((entry) {
                    return _TopLecturaCard(
                      posicio: entry.key + 1,
                      info: entry.value,
                      onTap: () => _obrirFitxa(entry.value),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _TopLecturaCard extends StatelessWidget {
  const _TopLecturaCard({
    required this.posicio,
    required this.info,
    required this.onTap,
  });

  final int posicio;
  final _TopLecturaInfo info;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: JocColors.card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: JocColors.green.withValues(alpha: 0.20)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: posicio <= 3
              ? JocColors.warning.withValues(alpha: 0.18)
              : JocColors.green.withValues(alpha: 0.14),
          foregroundColor: posicio <= 3 ? JocColors.warning : JocColors.green,
          child: Text(
            '$posicio',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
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
              Text(info.llibre.autor),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.verified_rounded, size: 16),
                    label: Text('${info.lectures} lectures'),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.rate_review_rounded, size: 16),
                    label: Text('${info.ressenyes} ressenyes'),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.star_rounded, size: 16),
                    label: Text(info.valoracioText),
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _TopLecturaBuilder {
  _TopLecturaBuilder(this.llibre);

  final LlibreCataleg llibre;
  final List<Llibre> lectures = [];

  _TopLecturaInfo build() {
    final ressenyes = lectures
        .where((lectura) => lectura.ressenya.trim().isNotEmpty)
        .length;
    final valorades = lectures.where((lectura) => lectura.valoracio > 0);
    final sumaValoracions = valorades.fold<int>(
      0,
      (total, lectura) => total + lectura.valoracio,
    );
    final valoracio = valorades.isNotEmpty
        ? sumaValoracions / valorades.length
        : llibre.totalRessenyes > 0
        ? llibre.sumaValoracions / llibre.totalRessenyes
        : 0.0;

    return _TopLecturaInfo(
      llibre: llibre,
      lectures: lectures.length,
      ressenyes: ressenyes > llibre.totalRessenyes
          ? ressenyes
          : llibre.totalRessenyes,
      valoracio: valoracio,
    );
  }
}

class _TopLecturaInfo {
  const _TopLecturaInfo({
    required this.llibre,
    required this.lectures,
    required this.ressenyes,
    required this.valoracio,
  });

  final LlibreCataleg llibre;
  final int lectures;
  final int ressenyes;
  final double valoracio;

  String get valoracioText {
    if (valoracio <= 0) {
      return AppTexts.catalegSenseValoracio;
    }

    return valoracio.toStringAsFixed(1);
  }
}
