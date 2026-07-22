import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/llibre.dart';
import '../services/classes_storage_service.dart';
import '../services/llibres_storage_service.dart';
import '../services/passaport_personal_storage_service.dart';
import '../services/docent_auth_service.dart';
import 'validacio_docent_page.dart';

class ProfessorValidacionsPage extends StatefulWidget {
  const ProfessorValidacionsPage({super.key, this.codiClasseInicial});

  final String? codiClasseInicial;

  @override
  State<ProfessorValidacionsPage> createState() =>
      _ProfessorValidacionsPageState();
}

class _ProfessorValidacionsPageState extends State<ProfessorValidacionsPage> {
  bool _carregant = true;
  String _cerca = '';

  final List<_ClasseValidacioInfo> _classesInfo = [];

  @override
  void initState() {
    super.initState();
    _carregarClasses();
  }

  Future<void> _carregarClasses() async {
    setState(() {
      _carregant = true;
    });

    final classes = await ClassesStorageService.carregarClasses();
    final infos = <_ClasseValidacioInfo>[];

    for (final classe in classes) {
      final llibres = <Llibre>[];
      final claus = <String>{};

      for (final alumne in classe.alumnes) {
        final llibresAlumne = await LlibresStorageService.carregarLlibres(
          alumne.codiAcces,
        );

        for (final llibre in llibresAlumne) {
          _afegirSenseDuplicar(
            llibres,
            claus,
            llibre.copyWith(
              codiClasse: classe.codi,
              alumneId: alumne.idLlista,
              alumneEtiqueta: alumne.etiqueta,
              codiAcces: alumne.codiAcces,
            ),
          );
        }
      }

      // Compatibilitat amb dades antigues guardades directament amb el codi de classe.
      final llibresAnticsClasse = await LlibresStorageService.carregarLlibres(
        classe.codi,
      );

      for (final llibre in llibresAnticsClasse) {
        _afegirSenseDuplicar(
          llibres,
          claus,
          llibre.copyWith(codiClasse: classe.codi),
        );
      }

      infos.add(
        _ClasseValidacioInfo.fromClasse(classe: classe, llibres: llibres),
      );
    }

    infos.sort((a, b) {
      final urgencia = b.totalUrgents.compareTo(a.totalUrgents);

      if (urgencia != 0) {
        return urgencia;
      }

      return b.totalLlibres.compareTo(a.totalLlibres);
    });

    if (!mounted) return;

    setState(() {
      _classesInfo
        ..clear()
        ..addAll(infos);
      _carregant = false;
    });

    final codiInicial = widget.codiClasseInicial;

    if (codiInicial != null && codiInicial.isNotEmpty) {
      final index = _classesInfo.indexWhere(
        (info) => info.classe.codi == codiInicial,
      );

      if (index != -1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _obrirClasse(index);
        });
      }
    }
  }

  String _clauLectura(Llibre llibre) {
    if (llibre.codiAcces.trim().isNotEmpty &&
        llibre.llibreId.trim().isNotEmpty) {
      return '${llibre.codiAcces.trim()}|id:${llibre.llibreId.trim()}';
    }

    return [
      llibre.codiAcces.trim(),
      llibre.alumneId.trim(),
      llibre.llibreId.trim(),
      llibre.titol.trim().toLowerCase(),
      llibre.autor.trim().toLowerCase(),
      llibre.pagines,
      llibre.dataAfegit,
    ].join('|');
  }

  void _afegirSenseDuplicar(
    List<Llibre> llibres,
    Set<String> claus,
    Llibre llibre,
  ) {
    final clau = _clauLectura(llibre);

    if (claus.add(clau)) {
      llibres.add(llibre);
    }
  }

  Future<void> _obrirClasse(int index) async {
    final info = _classesInfo[index];

    final llibresActualitzats = await Navigator.of(context).push<List<Llibre>>(
      MaterialPageRoute(
        builder: (_) => ValidacioDocentPage(llibres: info.llibres),
      ),
    );

    if (llibresActualitzats == null) {
      return;
    }

    for (final actualitzat in llibresActualitzats) {
      final anterior = info.llibres
          .where((item) => item.clientUid == actualitzat.clientUid)
          .firstOrNull;
      final validationChanged =
          anterior == null ||
          anterior.validacio != actualitzat.validacio ||
          anterior.visiblePublicament != actualitzat.visiblePublicament ||
          anterior.comentariProfessor != actualitzat.comentariProfessor;
      if (!validationChanged || actualitzat.serverId.trim().isEmpty) continue;

      final decisio = switch (actualitzat.validacio) {
        LlibreValidacio.validat => 'acceptada',
        LlibreValidacio.calAmpliar => 'cal_completar',
        LlibreValidacio.noValidat => 'no_acceptada',
        _ => '',
      };
      if (decisio.isEmpty) continue;

      try {
        await const DocentAuthService().validarLectura(
          lecturaId: actualitzat.serverId,
          decisio: decisio,
          visiblePublicament: actualitzat.visiblePublicament,
          comentari: actualitzat.comentariProfessor,
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No s’ha pogut guardar la validació: $error')),
        );
        return;
      }
    }

    final perAlumne = <String, List<Llibre>>{};

    for (final llibre in llibresActualitzats) {
      final codiAcces = llibre.codiAcces;

      if (codiAcces.isEmpty) {
        continue;
      }

      perAlumne.putIfAbsent(codiAcces, () => []);
      perAlumne[codiAcces]!.add(llibre);
    }

    for (final entry in perAlumne.entries) {
      await LlibresStorageService.guardarLlibres(
        codiClasse: entry.key,
        llibres: entry.value,
      );
    }

    final llibresPersonals =
        await PassaportPersonalStorageService.carregarLlibres();

    final passaportFusionat = PassaportPersonalStorageService.fusionar(
      base: llibresPersonals,
      entrants: llibresActualitzats,
    );

    await PassaportPersonalStorageService.guardarLlibres(passaportFusionat);

    final infoActualitzat = _ClasseValidacioInfo.fromClasse(
      classe: info.classe,
      llibres: llibresActualitzats,
    );

    if (!mounted) return;

    setState(() {
      _classesInfo[index] = infoActualitzat;
      _classesInfo.sort((a, b) {
        final urgencia = b.totalUrgents.compareTo(a.totalUrgents);

        if (urgencia != 0) {
          return urgencia;
        }

        return b.totalLlibres.compareTo(a.totalLlibres);
      });
    });

    final hiHaAcceptades = llibresActualitzats.any(
      (llibre) => llibre.validacio == LlibreValidacio.validat,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          hiHaAcceptades
              ? 'Revisió guardada. Joc Lector actualitzarà els reptes amb les lectures acceptades.'
              : 'Revisió guardada en ${info.classe.nom}.',
        ),
      ),
    );
  }

  bool _coincideix(_ClasseValidacioInfo info) {
    final query = _cerca.trim().toLowerCase();

    if (query.isEmpty) {
      return true;
    }

    final text = [
      info.classe.nom,
      info.classe.curs,
      info.classe.codi,
      info.classe.dataCreacio,
    ].join(' ').toLowerCase();

    return text.contains(query);
  }

  Color _colorPrincipal(_ClasseValidacioInfo info) {
    if (info.noValidats > 0) {
      return Colors.red.shade700;
    }

    if (info.calAmpliar > 0) {
      return Colors.orange.shade800;
    }

    if (info.pendents > 0) {
      return Colors.red.shade700;
    }

    if (info.validats > 0) {
      return const Color(0xFF3F7D58);
    }

    return Colors.blueGrey.shade700;
  }

  Color _colorFons(_ClasseValidacioInfo info) {
    if (info.noValidats > 0) {
      return Colors.red.shade50;
    }

    if (info.calAmpliar > 0) {
      return Colors.orange.shade50;
    }

    if (info.pendents > 0) {
      return Colors.red.shade50;
    }

    if (info.validats > 0) {
      return Colors.green.shade50;
    }

    return Colors.white;
  }

  Widget _badgeRoig(int value) {
    if (value <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.shade700,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$value',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _xip({
    required String text,
    required Color color,
    required IconData icon,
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

  @override
  Widget build(BuildContext context) {
    final visibles = _classesInfo.where(_coincideix).toList();

    final totalPendents = _classesInfo.fold<int>(
      0,
      (total, info) => total + info.pendents,
    );

    final totalCalAmpliar = _classesInfo.fold<int>(
      0,
      (total, info) => total + info.calAmpliar,
    );

    final totalNoValidats = _classesInfo.fold<int>(
      0,
      (total, info) => total + info.noValidats,
    );

    final totalUrgents = totalPendents + totalCalAmpliar + totalNoValidats;

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.lecturesPerRevisar),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: _carregarClasses,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualitzar',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _carregant
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: Icon(
                        Icons.fact_check_rounded,
                        size: 80,
                        color: Color(0xFF3F7D58),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppTexts.revisioDocent,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      totalUrgents == 0
                          ? 'No tens lectures pendents de revisar.'
                          : 'Tens $totalUrgents lectura/es pendent/s de revisió.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Buscar classes',
                        hintText: 'Nom, curs, codi, any...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _cerca = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          totalUrgents > 0
                              ? Icons.notification_important_rounded
                              : Icons.check_circle_rounded,
                          color: totalUrgents > 0
                              ? Colors.red.shade700
                              : const Color(0xFF3F7D58),
                        ),
                        title: Text('Classes: ${_classesInfo.length}'),
                        subtitle: Text(
                          'Pendents: $totalPendents · Cal ampliar: $totalCalAmpliar · No validats: $totalNoValidats',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _classesInfo.isEmpty
                          ? const Center(
                              child: Text(
                                'Encara no tens classes creades.\nCrea-les en "${AppTexts.classesLectores}" i després tornem ací.',
                                textAlign: TextAlign.center,
                              ),
                            )
                          : visibles.isEmpty
                          ? const Center(
                              child: Text(
                                'No hi ha cap classe que coincidisca amb la cerca.',
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ListView.builder(
                              itemCount: visibles.length,
                              itemBuilder: (context, visibleIndex) {
                                final info = visibles[visibleIndex];
                                final originalIndex = _classesInfo.indexOf(
                                  info,
                                );

                                final color = _colorPrincipal(info);

                                return Card(
                                  color: _colorFons(info),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: color.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: ListTile(
                                    leading: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Icon(
                                          info.totalUrgents > 0
                                              ? Icons.class_rounded
                                              : Icons.check_circle_rounded,
                                          color: color,
                                          size: 32,
                                        ),
                                        Positioned(
                                          right: -10,
                                          top: -8,
                                          child: _badgeRoig(info.totalUrgents),
                                        ),
                                      ],
                                    ),
                                    title: Text(
                                      info.classe.nom,
                                      style: TextStyle(
                                        fontWeight: info.totalUrgents > 0
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${info.classe.curs} · Codi ${info.classe.codi}',
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: [
                                              _xip(
                                                text:
                                                    'Llibres ${info.totalLlibres}',
                                                color: Colors.blueGrey.shade700,
                                                icon: Icons.menu_book_rounded,
                                              ),
                                              if (info.pendents > 0)
                                                _xip(
                                                  text:
                                                      'Pendents ${info.pendents}',
                                                  color: Colors.red.shade700,
                                                  icon: Icons
                                                      .hourglass_top_rounded,
                                                ),
                                              if (info.calAmpliar > 0)
                                                _xip(
                                                  text:
                                                      'Cal ampliar ${info.calAmpliar}',
                                                  color: Colors.orange.shade800,
                                                  icon: Icons.edit_note_rounded,
                                                ),
                                              if (info.noValidats > 0)
                                                _xip(
                                                  text:
                                                      'No validats ${info.noValidats}',
                                                  color: Colors.red.shade700,
                                                  icon: Icons.cancel_rounded,
                                                ),
                                              if (info.validats > 0)
                                                _xip(
                                                  text:
                                                      'Validats ${info.validats}',
                                                  color: const Color(
                                                    0xFF3F7D58,
                                                  ),
                                                  icon: Icons.verified_rounded,
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    isThreeLine: true,
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () => _obrirClasse(originalIndex),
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
  }
}

class _ClasseValidacioInfo {
  const _ClasseValidacioInfo({
    required this.classe,
    required this.llibres,
    required this.pendents,
    required this.calAmpliar,
    required this.noValidats,
    required this.validats,
  });

  final ClasseLectora classe;
  final List<Llibre> llibres;
  final int pendents;
  final int calAmpliar;
  final int noValidats;
  final int validats;

  int get totalLlibres => llibres.length;

  int get totalUrgents => pendents + calAmpliar + noValidats;

  factory _ClasseValidacioInfo.fromClasse({
    required ClasseLectora classe,
    required List<Llibre> llibres,
  }) {
    final pendents = llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.pendent)
        .length;

    final calAmpliar = llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.calAmpliar)
        .length;

    final noValidats = llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.noValidat)
        .length;

    final validats = llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.validat)
        .length;

    return _ClasseValidacioInfo(
      classe: classe,
      llibres: llibres,
      pendents: pendents,
      calAmpliar: calAmpliar,
      noValidats: noValidats,
      validats: validats,
    );
  }
}
