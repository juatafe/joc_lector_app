import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../services/cataleg_llibres_service.dart';

class AfegirLlibrePage extends StatefulWidget {
  const AfegirLlibrePage({super.key, this.cercaInicial = '', this.ajuda = ''});

  final String cercaInicial;
  final String ajuda;

  @override
  State<AfegirLlibrePage> createState() => _AfegirLlibrePageState();
}

class _AfegirLlibrePageState extends State<AfegirLlibrePage> {
  final _formKey = GlobalKey<FormState>();

  final _cercaController = TextEditingController();
  final _titolController = TextEditingController();
  final _autorController = TextEditingController();
  final _editorialController = TextEditingController();
  final _isbnController = TextEditingController();
  final _paginesController = TextEditingController();

  List<LlibreCataleg> _resultats = [];
  List<LlibreCataleg> _resultatsExterns = [];
  bool _mostrarManual = false;
  bool _carregant = false;
  bool _cercantExtern = false;
  String _errorExtern = '';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    if (widget.cercaInicial.trim().isNotEmpty) {
      _cercaController.text = widget.cercaInicial.trim();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _buscar(_cercaController.text),
      );
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _cercaController.dispose();
    _titolController.dispose();
    _autorController.dispose();
    _editorialController.dispose();
    _isbnController.dispose();
    _paginesController.dispose();
    super.dispose();
  }

  Future<void> _buscar(String text) async {
    if (text.trim().isEmpty) {
      setState(() {
        _resultats = [];
        _resultatsExterns = [];
      });
      return;
    }

    final resultats = await CatalegLlibresService.buscar(text);

    if (!mounted) {
      return;
    }

    setState(() {
      _resultats = resultats;
    });

    _cercarExtern(text);
  }

  Future<void> _cercarExtern(String text) async {
    _debounceTimer?.cancel();

    if (text.trim().length < 2) {
      if (mounted) {
        setState(() {
          _resultatsExterns = [];
          _cercantExtern = false;
          _errorExtern = '';
        });
      }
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
          _resultatsExterns = resultats
              .map((resultat) => resultat.millorEdicio)
              .toList();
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

  void _seleccionarLlibreCataleg(LlibreCataleg llibreCataleg) {
    Navigator.of(context).pop(
      Llibre(
        llibreId: llibreCataleg.id,
        titol: llibreCataleg.titol,
        autor: llibreCataleg.autor,
        pagines: llibreCataleg.pagines,
        isbn: llibreCataleg.isbn,
        editorial: llibreCataleg.editorial,
        portadaUrl: llibreCataleg.portadaUrl,
        portadaLocalPath: llibreCataleg.portadaLocalPath,
      ),
    );
  }

  Future<void> _seleccionarExtern(LlibreCataleg extern) async {
    final existent = await CatalegLlibresService.buscarPerIsbn(extern.isbn);
    final llibre = existent ?? extern;
    await CatalegLlibresService.afegirLlibre(
      llibre.copyWith(pendentRevisio: true),
    );

    if (!mounted) return;
    Navigator.of(context).pop(
      Llibre(
        llibreId: llibre.id,
        titol: llibre.titol,
        autor: llibre.autor,
        pagines: llibre.pagines,
        isbn: llibre.isbn,
        editorial: llibre.editorial,
        portadaUrl: llibre.portadaUrl,
        portadaLocalPath: llibre.portadaLocalPath,
      ),
    );
  }

  Future<void> _guardarManual() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _carregant = true;
    });

    final titol = _titolController.text.trim();
    final autor = _autorController.text.trim();
    final editorial = _editorialController.text.trim();
    final isbn = _isbnController.text.trim();
    final pagines = int.parse(_paginesController.text.trim());

    final llibreNou = Llibre(
      titol: titol,
      autor: autor,
      pagines: pagines,
      isbn: isbn,
      editorial: editorial,
    );

    final fitxaCataleg = await CatalegLlibresService.obtenirOCrearDesDeLectura(
      llibreNou,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _carregant = false;
    });

    Navigator.of(context).pop(
      llibreNou.copyWith(
        llibreId: fitxaCataleg.id,
        titol: fitxaCataleg.titol,
        autor: fitxaCataleg.autor,
        pagines: fitxaCataleg.pagines,
        isbn: fitxaCataleg.isbn,
        editorial: fitxaCataleg.editorial,
        portadaUrl: fitxaCataleg.portadaUrl,
        portadaLocalPath: fitxaCataleg.portadaLocalPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.form,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.registrarTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.add_circle_rounded,
                  size: 80,
                  color: Color(0xFF3F7D58),
                ),
                const SizedBox(height: 24),
                if (widget.ajuda.trim().isNotEmpty) ...[
                  Card(
                    color: const Color(0xFFE3EFE5),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(widget.ajuda),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _cercaController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.catalegBuscar,
                    hintText: AppTexts.catalegBuscarHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: _buscar,
                ),
                const SizedBox(height: 12),
                if (_resultats.isNotEmpty)
                  ..._resultats.map(
                    (llibre) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.menu_book_rounded),
                        title: Text(llibre.titol),
                        subtitle: Text(
                          '${llibre.autor} · ${llibre.pagines} pàgines'
                          '${llibre.editorial.trim().isNotEmpty ? '\n${AppTexts.catalegEditorialLabel}: ${llibre.editorial}' : ''}'
                          '${llibre.isbn.trim().isNotEmpty ? '\n${AppTexts.catalegIsbnLabel}: ${llibre.isbn}' : ''}',
                        ),
                        isThreeLine:
                            llibre.editorial.trim().isNotEmpty ||
                            llibre.isbn.trim().isNotEmpty,
                        trailing: llibre.pendentRevisio
                            ? const Chip(
                                label: Text(AppTexts.catalegPendentRevisio),
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                        onTap: () => _seleccionarLlibreCataleg(llibre),
                      ),
                    ),
                  ),
                if (_cercantExtern) ...[
                  const SizedBox(height: 12),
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
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (!_cercantExtern &&
                    _resultatsExterns.isEmpty &&
                    _errorExtern.isNotEmpty &&
                    _cercaController.text.trim().length >= 2) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _errorExtern,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                if (!_cercantExtern && _resultatsExterns.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Fonts públiques (${_resultatsExterns.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._resultatsExterns.map(
                    (llibre) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.language_rounded),
                        title: Text(llibre.titol),
                        subtitle: Text(
                          '${llibre.autor}${llibre.editorial.trim().isNotEmpty ? '\n${AppTexts.catalegEditorialLabel}: ${llibre.editorial}' : ''}'
                          '${llibre.isbn.trim().isNotEmpty ? '\n${AppTexts.catalegIsbnLabel}: ${llibre.isbn}' : ''}',
                        ),
                        isThreeLine:
                            llibre.editorial.trim().isNotEmpty ||
                            llibre.isbn.trim().isNotEmpty,
                        trailing: const Icon(Icons.add_circle_outline_rounded),
                        onTap: () => _seleccionarExtern(llibre),
                      ),
                    ),
                  ),
                ],
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _mostrarManual = true;
                    });
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text(AppTexts.catalegNoTrobatAfegir),
                ),
                if (_mostrarManual) ...[
                  const SizedBox(height: 16),
                  Text(
                    AppTexts.nouLlibre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titolController,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: AppTexts.titolLabel,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.menu_book_rounded),
                    ),
                    validator: (value) {
                      if (!_mostrarManual) {
                        return null;
                      }

                      if (value == null || value.trim().isEmpty) {
                        return 'Escriu el títol del llibre.';
                      }

                      if (_comptarParaules(value) > 12) {
                        return 'El títol pot tindre com a màxim 12 paraules.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _autorController,
                    maxLength: 70,
                    decoration: const InputDecoration(
                      labelText: AppTexts.autorLabel,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                    validator: (value) {
                      if (!_mostrarManual) {
                        return null;
                      }

                      if (value == null || value.trim().isEmpty) {
                        return 'Escriu l’autor o autora.';
                      }

                      if (_comptarParaules(value) > 10) {
                        return 'L’autor pot tindre com a màxim 10 paraules.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _editorialController,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      labelText: AppTexts.catalegEditorialLabel,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business_rounded),
                    ),
                    validator: (value) {
                      if (_comptarParaules(value ?? '') > 8) {
                        return 'L’editorial pot tindre com a màxim 8 paraules.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _isbnController,
                    maxLength: 17,
                    decoration: const InputDecoration(
                      labelText: AppTexts.catalegIsbnLabel,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.qr_code_rounded),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';

                      if (text.isEmpty) {
                        return null;
                      }

                      final net = text.replaceAll(RegExp(r'[\s-]'), '');

                      if (!RegExp(r'^[0-9Xx]{10,13}$').hasMatch(net)) {
                        return 'Escriu un ISBN vàlid de 10 o 13 caràcters.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _paginesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: AppTexts.paginesLabel,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers_rounded),
                    ),
                    validator: (value) {
                      if (!_mostrarManual) {
                        return null;
                      }

                      if (value == null || value.trim().isEmpty) {
                        return 'Escriu el nombre de pàgines.';
                      }

                      final pagines = int.tryParse(value.trim());

                      if (pagines == null || pagines <= 0 || pagines > 3000) {
                        return 'Escriu un nombre de pàgines entre 1 i 3000.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _carregant ? null : _guardarManual,
                    icon: _carregant
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_rounded),
                    label: const Text(AppTexts.guardaLlibre),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _comptarParaules(String text) {
    return RegExp(r'\S+').allMatches(text.trim()).length;
  }
}
