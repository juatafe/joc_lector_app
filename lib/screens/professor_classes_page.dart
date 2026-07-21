import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/classe_lectora.dart';
import '../services/auth_storage_service.dart';
import '../services/centre_storage_service.dart';
import '../services/docent_auth_service.dart';
import '../services/teacher_classes_repository.dart';
import 'professor_classe_detall_page.dart';
import '../i18n/app_texts.dart';
import 'professor_validacions_page.dart';

class ProfessorClassesPage extends StatefulWidget {
  const ProfessorClassesPage({super.key});

  @override
  State<ProfessorClassesPage> createState() => _ProfessorClassesPageState();
}

class _ProfessorClassesPageState extends State<ProfessorClassesPage> {
  final List<ClasseLectora> _classes = [];
  bool _carregant = true;
  bool _creantClasse = false;
  bool _actualitzant = false;
  String _errorActualitzacio = '';
  final _repository = const TeacherClassesRepository();
  static const _maxAlumnesPerClasse = 40;
  static const _maxClassesPerProfessor = 10;

  static const _animals = [
    'Rabosa',
    'Oroneta',
    'Eriçó',
    'Polp',
    'Mussol',
    'Sargantana',
    'Dofí',
    'Teixó',
    'Fardatxo',
    'Tortuga',
    'Cadernera',
    'Llúdria',
    'Gavina',
    'Falciot',
    'Granota',
    'Cavallet',
    'Libèl·lula',
    'Esquirol',
    'Rossinyol',
    'Cabra',
    'Llop',
    'Àguila',
    'Ratpenat',
    'Cérvol',
    'Caragol',
    'Abella',
    'Papallona',
    'Manta',
    'Balena',
    'Tord',
  ];

  @override
  void initState() {
    super.initState();
    _carregarClasses();
  }

  Future<void> _carregarClasses() async {
    final cached = await _repository.getCachedTeacherClasses();
    if (mounted) {
      setState(() {
        _classes
          ..clear()
          ..addAll(cached);
        _carregant = cached.isEmpty;
        _actualitzant = true;
        _errorActualitzacio = '';
      });
    }

    try {
      final classes = await _repository.syncTeacherClasses();
      if (!mounted) return;
      setState(() {
        _classes
          ..clear()
          ..addAll(classes);
        _carregant = false;
        _actualitzant = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregant = false;
        _actualitzant = false;
        _errorActualitzacio = cached.isEmpty
            ? 'No s’han pogut carregar les classes.'
            : 'No hem pogut actualitzar les classes. Estàs veient l’última informació disponible.';
      });
    }
  }

  String _generarCodiClasse() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final code = List.generate(
      6,
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    return code;
  }

  String _generarCodiClasseUnic() {
    final existents = _classes.map((classe) => classe.codi).toSet();
    var codi = _generarCodiClasse();

    while (existents.contains(codi)) {
      codi = _generarCodiClasse();
    }

    return codi;
  }

  String _netejaCodi(String text) {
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

  String _sufixAleatori() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();

    return List.generate(2, (_) => chars[random.nextInt(chars.length)]).join();
  }

  String _nomClasseUnic({required String nom, required String curs}) {
    final nomNet = nom.trim();
    final cursNet = curs.trim();
    final clauNova = '${_netejaCodi(nomNet)}|${_netejaCodi(cursNet)}';
    final existeix = _classes.any((classe) {
      final clauClasse =
          '${_netejaCodi(classe.nom)}|${_netejaCodi(classe.curs)}';

      return clauClasse == clauNova;
    });

    if (!existeix) {
      return nomNet;
    }

    final base = _netejaCodi(nomNet).padRight(3, 'X').substring(0, 3);
    var candidat = '$nomNet $base${_sufixAleatori()}';
    final nomsExistents = _classes
        .map((classe) => _netejaCodi(classe.nom))
        .toSet();

    while (nomsExistents.contains(_netejaCodi(candidat))) {
      candidat = '$nomNet $base${_sufixAleatori()}';
    }

    return candidat;
  }

  List<AlumneClasse> _generarAlumnesClasse(int total) {
    final alumnes = <AlumneClasse>[];

    for (var i = 1; i <= total; i++) {
      final animal = _animals[(i - 1) % _animals.length];
      final ordre = i.toString().padLeft(2, '0');
      final idLlista = 'id$ordre';
      final animalCodi = _netejaCodi(animal);
      final codiAcces = '$animalCodi-$ordre-${_sufixAleatori()}';

      alumnes.add(
        AlumneClasse(
          ordre: i,
          idLlista: idLlista,
          animal: animal,
          codiAcces: codiAcces,
        ),
      );
    }

    return alumnes;
  }

  Future<void> _crearClasse() async {
    if (_classes.length >= _maxClassesPerProfessor) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.limitClassesProfessorMissatge)),
      );
      return;
    }

    final nomController = TextEditingController();
    final cursController = TextEditingController();
    final alumnesController = TextEditingController(text: '26');

    final novaClasse = await showDialog<ClasseLectora>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.novaClasseTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: AppTexts.nomClasse,
                  hintText: AppTexts.nomClasseHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cursController,
                decoration: const InputDecoration(
                  labelText: AppTexts.cursGrup,
                  hintText: AppTexts.cursGrupHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: alumnesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: AppTexts.nombreAlumnes,
                  hintText: AppTexts.nombreAlumnesHint,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel·lar'),
            ),
            FilledButton(
              onPressed: () {
                final nom = nomController.text.trim();
                final curs = cursController.text.trim();
                final totalAlumnes = int.tryParse(
                  alumnesController.text.trim(),
                );

                if (nom.isEmpty || curs.isEmpty) {
                  return;
                }

                if (totalAlumnes == null || totalAlumnes <= 0) {
                  return;
                }

                if (totalAlumnes > _maxAlumnesPerClasse) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(AppTexts.limitAlumnesClasseMissatge),
                    ),
                  );
                  return;
                }

                Navigator.of(context).pop(
                  ClasseLectora(
                    nom: _nomClasseUnic(nom: nom, curs: curs),
                    curs: curs,
                    codi: _generarCodiClasseUnic(),
                    dataCreacio: DateTime.now().toIso8601String(),
                    alumnes: _generarAlumnesClasse(totalAlumnes),
                  ),
                );
              },
              child: const Text('Crear'),
            ),
          ],
        );
      },
    );

    nomController.dispose();
    cursController.dispose();
    alumnesController.dispose();

    if (novaClasse == null) {
      return;
    }

    setState(() {
      _creantClasse = true;
    });

    late final ClasseLectora classeAmbVincle;

    try {
      final centre = await CentreStorageService.carregarCentre();
      final sessio = await AuthStorageService.carregarSessio();
      final centreId = centre?.id.trim().isNotEmpty == true
          ? centre!.id
          : sessio?.centreId?.toString() ?? '';
      final classeServidor = await const DocentAuthService().crearClasse(
        nom: novaClasse.nom,
        curs: novaClasse.curs,
        nombreAlumnes: novaClasse.alumnes.length,
        centreId: centreId,
        codiLocal: novaClasse.codi,
        alumnesPayload: novaClasse.alumnes.map((a) => a.toJson()).toList(),
      );

      classeAmbVincle = classeServidor.copyWith(
        codi: classeServidor.codi.isNotEmpty
            ? classeServidor.codi
            : novaClasse.codi,
        alumnes: classeServidor.alumnes.isNotEmpty
            ? classeServidor.alumnes
            : novaClasse.alumnes,
        centreId: classeServidor.centreId.isNotEmpty
            ? classeServidor.centreId
            : centreId,
        docentEmail: classeServidor.docentEmail.isNotEmpty
            ? classeServidor.docentEmail
            : sessio?.email ?? '',
        dataCreacio: classeServidor.dataCreacio.isNotEmpty
            ? classeServidor.dataCreacio
            : DateTime.now().toIso8601String(),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    } finally {
      if (mounted) {
        setState(() {
          _creantClasse = false;
        });
      }
    }

    if (!mounted) return;

    setState(() {
      _classes.add(classeAmbVincle);
    });

    await _carregarClasses();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF3F7D58),
            size: 48,
          ),
          title: Text(
            '${AppTexts.classeCreada} ${classeAmbVincle.totalAlumnes} ${AppTexts.codisIndividuals}',
          ),
          content: const Text(AppTexts.classeCreadaMissatge),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppTexts.classeCreadaEntes),
            ),
          ],
        );
      },
    );
  }

  Future<void> _copiarCodi(ClasseLectora classe) async {
    await Clipboard.setData(ClipboardData(text: classe.codi));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppTexts.codiCopiat} ${classe.codi}')),
    );
  }

  Future<void> _eliminarClasse(int index) async {
    final classe = _classes[index];

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.eliminarClasse),
          content: Text(
            '${AppTexts.eliminarClasseConfirm} "${classe.nom}"?\n\n'
            '${AppTexts.eliminarClasseText}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel·lar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    try {
      await const DocentAuthService().eliminarClasse(
        classeId: classe.serverId,
        codiClasse: classe.codi,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut eliminar la classe.')),
      );
      return;
    }

    setState(() {
      _classes.removeAt(index);
    });

    await _carregarClasses();
  }

  void _obrirValidacions(ClasseLectora classe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ProfessorValidacionsPage(codiClasseInicial: classe.codi),
      ),
    );
  }

  Future<void> _obrirDetallClasse(ClasseLectora classe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfessorClasseDetallPage(classe: classe),
      ),
    );
    await _carregarClasses();
  }

  String _formatData(String iso) {
    final data = DateTime.tryParse(iso);

    if (data == null) {
      return '';
    }

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final any = data.year.toString();

    return '$dia/$mes/$any';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.classesTitle),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: _actualitzant ? null : _carregarClasses,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualitzar',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _carregant
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Carregant les teues classes…'),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.class_rounded,
                      size: 80,
                      color: Color(0xFF3F7D58),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppTexts.classesTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppTexts.classesSubtitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (_actualitzant) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 6),
                      const Text('Actualitzant classes…'),
                    ],
                    if (_errorActualitzacio.isNotEmpty) ...[
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.cloud_off_rounded),
                          title: Text(_errorActualitzacio),
                          trailing: TextButton(
                            onPressed: _carregarClasses,
                            child: const Text('Tornar-ho a provar'),
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: _classes.isEmpty
                          ? const Center(
                              child: Text(
                                AppTexts.classesBuides,
                                textAlign: TextAlign.center,
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _carregarClasses,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: _classes.length,
                                itemBuilder: (context, index) {
                                  final classe = _classes[index];

                                  return Card(
                                    child: ListTile(
                                      leading: const Icon(
                                        Icons.menu_book_rounded,
                                        color: Color(0xFF3F7D58),
                                      ),
                                      title: Text(classe.nom),
                                      subtitle: Text(
                                        '${classe.curs}\n'
                                        'Codi: ${classe.codi} · ${classe.totalAlumnes} alumnes · ${_formatData(classe.dataCreacio)}',
                                      ),
                                      isThreeLine: true,
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'detall') {
                                            _obrirDetallClasse(classe);
                                          }

                                          if (value == 'validacions') {
                                            _obrirValidacions(classe);
                                          }

                                          if (value == 'copiar') {
                                            _copiarCodi(classe);
                                          }

                                          if (value == 'eliminar') {
                                            _eliminarClasse(index);
                                          }
                                        },
                                        itemBuilder: (context) {
                                          return const [
                                            PopupMenuItem(
                                              value: 'detall',
                                              child: Text('Obrir classe'),
                                            ),
                                            PopupMenuItem(
                                              value: 'validacions',
                                              child: Text(
                                                AppTexts.validacionsDirectes,
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'copiar',
                                              child: Text(AppTexts.copiarCodi),
                                            ),
                                            PopupMenuItem(
                                              value: 'eliminar',
                                              child: Text(
                                                AppTexts.eliminarClasse,
                                              ),
                                            ),
                                          ];
                                        },
                                      ),
                                      onTap: () => _obrirDetallClasse(classe),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                    FilledButton.icon(
                      onPressed: _creantClasse ? null : _crearClasse,
                      icon: _creantClasse
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_rounded),
                      label: Text(
                        _creantClasse ? 'Creant...' : AppTexts.crearClasse,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
