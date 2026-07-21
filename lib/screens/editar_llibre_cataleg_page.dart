import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n/app_texts.dart';
import '../models/llibre_cataleg.dart';
import '../services/cataleg_llibres_service.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';

class EditarLlibreCatalegPage extends StatefulWidget {
  const EditarLlibreCatalegPage({super.key, this.llibre});

  final LlibreCataleg? llibre;

  @override
  State<EditarLlibreCatalegPage> createState() =>
      _EditarLlibreCatalegPageState();
}

class _EditarLlibreCatalegPageState extends State<EditarLlibreCatalegPage> {
  static const _maxPortadaBytes = 700 * 1024;

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titolController;
  late final TextEditingController _subtitolController;
  late final TextEditingController _autorController;
  late final TextEditingController _editorialController;
  late final TextEditingController _isbnController;
  late final TextEditingController _anyPublicacioController;
  String _idiomaSeleccionada = '';
  late final TextEditingController _paginesController;
  late final TextEditingController _etiquetesController;
  late final TextEditingController _sinopsiController;
  String _portadaBase64 = '';

  bool _guardant = false;
  bool _seleccionantPortada = false;

  @override
  void initState() {
    super.initState();
    final llibre = widget.llibre;

    _titolController = TextEditingController(text: llibre?.titol ?? '');
    _subtitolController = TextEditingController(text: llibre?.subtitol ?? '');
    _autorController = TextEditingController(text: llibre?.autor ?? '');
    _editorialController = TextEditingController(text: llibre?.editorial ?? '');
    _isbnController = TextEditingController(text: llibre?.isbn ?? '');
    _anyPublicacioController = TextEditingController(
      text: llibre?.anyPublicacio ?? '',
    );
    _idiomaSeleccionada = llibre?.idioma ?? '';
    _paginesController = TextEditingController(
      text: llibre == null || llibre.pagines <= 0 ? '' : '${llibre.pagines}',
    );
    _etiquetesController = TextEditingController(
      text: (llibre?.etiquetes ?? const []).join(', '),
    );
    _sinopsiController = TextEditingController(text: llibre?.sinopsi ?? '');
    _portadaBase64 = llibre?.portadaBase64 ?? '';
  }

  @override
  void dispose() {
    _titolController.dispose();
    _subtitolController.dispose();
    _autorController.dispose();
    _editorialController.dispose();
    _isbnController.dispose();
    _anyPublicacioController.dispose();
    _paginesController.dispose();
    _etiquetesController.dispose();
    _sinopsiController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _guardant = true;
    });

    final ara = DateTime.now().toIso8601String();
    final llibreAnterior = widget.llibre;
    final llibre = LlibreCataleg(
      id:
          llibreAnterior?.id ??
          'llibre_${DateTime.now().microsecondsSinceEpoch}',
      titol: _titolController.text.trim(),
      subtitol: _subtitolController.text.trim(),
      autor: _autorController.text.trim(),
      editorial: _editorialController.text.trim(),
      isbn: _isbnController.text.trim(),
      anyPublicacio: _anyPublicacioController.text.trim(),
      idioma: _idiomaSeleccionada,
      pagines: int.tryParse(_paginesController.text.trim()) ?? 0,
      etiquetes: _etiquetesController.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      sinopsi: _sinopsiController.text.trim(),
      portadaUrl: llibreAnterior?.portadaUrl ?? '',
      portadaLocalPath: '',
      portadaBase64: _portadaBase64,
      pendentRevisio: llibreAnterior?.pendentRevisio ?? false,
      actiu: llibreAnterior?.actiu ?? true,
      totalRessenyes: llibreAnterior?.totalRessenyes ?? 0,
      sumaValoracions: llibreAnterior?.sumaValoracions ?? 0,
      seguimentActiu: llibreAnterior?.seguimentActiu ?? false,
      creatPer: llibreAnterior?.creatPer.isNotEmpty == true
          ? llibreAnterior!.creatPer
          : 'docent',
      dataCreacio: llibreAnterior?.dataCreacio.isNotEmpty == true
          ? llibreAnterior!.dataCreacio
          : ara,
      dataActualitzacio: ara,
    );

    await CatalegLlibresService.actualitzarLlibre(llibre);

    if (!mounted) {
      return;
    }

    setState(() {
      _guardant = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.catalegLlibreGuardat)),
    );

    Navigator.of(context).pop(true);
  }

  Future<void> _seleccionarPortada() async {
    if (_seleccionantPortada) {
      return;
    }

    setState(() {
      _seleccionantPortada = true;
    });

    try {
      final imatge = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 82,
        requestFullMetadata: false,
      );

      if (imatge == null) {
        return;
      }

      final bytes = await imatge.readAsBytes();

      if (bytes.length > _maxPortadaBytes) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.catalegPortadaMassaGran)),
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _portadaBase64 = base64Encode(bytes);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.catalegPortadaCarregada)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.catalegPortadaError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _seleccionantPortada = false;
        });
      }
    }
  }

  void _llevarPortada() {
    setState(() {
      _portadaBase64 = '';
    });
  }

  String? _validarParaules(
    String? value,
    int maxParaules,
    String camp, {
    bool obligatori = true,
  }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return obligatori ? 'Escriu $camp.' : null;
    }

    final paraules = _comptarParaules(text);

    if (paraules > maxParaules) {
      return '$camp pot tindre com a màxim $maxParaules paraules.';
    }

    return null;
  }

  String? _validarIsbn(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final net = text.replaceAll(RegExp(r'[\s-]'), '');

    if (!RegExp(r'^[0-9Xx]{10,13}$').hasMatch(net)) {
      return 'Escriu un ISBN vàlid de 10 o 13 caràcters.';
    }

    return null;
  }

  String? _validarAny(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final any = int.tryParse(text);
    final anyMaxim = DateTime.now().year + 1;

    if (any == null || any < 1400 || any > anyMaxim) {
      return 'Escriu un any entre 1400 i $anyMaxim.';
    }

    return null;
  }

  String? _validarPagines(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Escriu el nombre de pàgines.';
    }

    final pagines = int.tryParse(text);

    if (pagines == null || pagines <= 0 || pagines > 3000) {
      return 'Escriu un nombre de pàgines entre 1 i 3000.';
    }

    return null;
  }

  String? _validarEtiquetes(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final etiquetes = text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (etiquetes.length > 12) {
      return 'Usa com a màxim 12 etiquetes.';
    }

    for (final etiqueta in etiquetes) {
      if (_comptarParaules(etiqueta) > 4) {
        return 'Cada etiqueta pot tindre com a màxim 4 paraules.';
      }
    }

    return null;
  }

  int _comptarParaules(String text) {
    return RegExp(r'\S+').allMatches(text.trim()).length;
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: widget.llibre == null
          ? AppTexts.catalegAfegirLlibre
          : AppTexts.catalegEditarLlibre,
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              JocHeader(
                icon: Icons.edit_note_rounded,
                title: widget.llibre == null
                    ? AppTexts.catalegAfegirLlibre
                    : AppTexts.catalegEditarLlibre,
                subtitle: _autorController.text.trim().isEmpty
                    ? AppTexts.catalegTitle
                    : _autorController.text.trim(),
                compact: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titolController,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: AppTexts.titolLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escriu el títol del llibre.';
                  }

                  return _validarParaules(value, 12, AppTexts.titolLabel);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitolController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegSubtitolLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validarParaules(
                  value,
                  16,
                  AppTexts.catalegSubtitolLabel,
                  obligatori: false,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _autorController,
                maxLength: 70,
                decoration: const InputDecoration(
                  labelText: AppTexts.autorLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escriu l’autor o autora.';
                  }

                  return _validarParaules(value, 10, AppTexts.autorLabel);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _editorialController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegEditorialLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validarParaules(
                  value,
                  20,
                  AppTexts.catalegEditorialLabel,
                  obligatori: false,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _isbnController,
                maxLength: 17,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegIsbnLabel,
                  border: OutlineInputBorder(),
                ),
                validator: _validarIsbn,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _anyPublicacioController,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegAnyPublicacioLabel,
                  border: OutlineInputBorder(),
                ),
                validator: _validarAny,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _idiomaSeleccionada.isEmpty
                    ? null
                    : _idiomaSeleccionada,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegIdiomaLabel,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Sense especificar')),
                  DropdownMenuItem(value: 'Valencià', child: Text('Valencià')),
                  DropdownMenuItem(value: 'Castellà', child: Text('Castellà')),
                  DropdownMenuItem(value: 'Català', child: Text('Català')),
                  DropdownMenuItem(value: 'Anglès', child: Text('Anglès')),
                  DropdownMenuItem(value: 'Francès', child: Text('Francès')),
                  DropdownMenuItem(value: 'Alemany', child: Text('Alemany')),
                  DropdownMenuItem(value: 'Italià', child: Text('Italià')),
                  DropdownMenuItem(
                    value: 'Portuguès',
                    child: Text('Portuguès'),
                  ),
                  DropdownMenuItem(value: 'Japonès', child: Text('Japonès')),
                  DropdownMenuItem(value: 'Xinès', child: Text('Xinès')),
                  DropdownMenuItem(value: 'Àrab', child: Text('Àrab')),
                ],
                onChanged: (value) {
                  setState(() {
                    _idiomaSeleccionada = value ?? '';
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paginesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: AppTexts.paginesLabel,
                  border: OutlineInputBorder(),
                ),
                validator: _validarPagines,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _etiquetesController,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegEtiquetesLabel,
                  hintText: AppTexts.catalegEtiquetesHint,
                  border: OutlineInputBorder(),
                ),
                validator: _validarEtiquetes,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sinopsiController,
                maxLength: 600,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegSinopsiLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validarParaules(
                  value,
                  90,
                  AppTexts.catalegSinopsiLabel,
                  obligatori: false,
                ),
              ),
              const SizedBox(height: 4),
              _PortadaPicker(
                portadaBase64: _portadaBase64,
                seleccionant: _seleccionantPortada,
                onSeleccionar: _seleccionarPortada,
                onLlevar: _llevarPortada,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _guardant ? null : _guardar,
                icon: _guardant
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded),
                label: const Text(AppTexts.catalegGuardarLlibre),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PortadaPicker extends StatelessWidget {
  const _PortadaPicker({
    required this.portadaBase64,
    required this.seleccionant,
    required this.onSeleccionar,
    required this.onLlevar,
  });

  final String portadaBase64;
  final bool seleccionant;
  final VoidCallback onSeleccionar;
  final VoidCallback onLlevar;

  @override
  Widget build(BuildContext context) {
    final tePortada = portadaBase64.trim().isNotEmpty;
    Uint8List? bytes;

    if (tePortada) {
      try {
        bytes = base64Decode(portadaBase64);
      } catch (_) {
        bytes = null;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppTexts.catalegPortadaLabel,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 92,
              height: 124,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFE2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2F7D4F)),
              ),
              clipBehavior: Clip.antiAlias,
              child: bytes == null
                  ? const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFF2F7D4F),
                      size: 42,
                    )
                  : Image.memory(bytes, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: seleccionant ? null : onSeleccionar,
                    icon: seleccionant
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.folder_open_rounded),
                    label: Text(
                      seleccionant
                          ? 'Obrint...'
                          : tePortada
                          ? AppTexts.catalegCanviarPortada
                          : AppTexts.catalegAfegirPortada,
                    ),
                  ),
                  if (tePortada)
                    TextButton.icon(
                      onPressed: onLlevar,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text(AppTexts.catalegLlevarPortada),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
