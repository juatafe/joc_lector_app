import 'package:flutter/material.dart';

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
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titolController;
  late final TextEditingController _subtitolController;
  late final TextEditingController _autorController;
  late final TextEditingController _editorialController;
  late final TextEditingController _isbnController;
  late final TextEditingController _anyPublicacioController;
  late final TextEditingController _idiomaController;
  late final TextEditingController _paginesController;
  late final TextEditingController _etiquetesController;
  late final TextEditingController _sinopsiController;
  late final TextEditingController _portadaUrlController;
  late final TextEditingController _portadaLocalPathController;
  late final TextEditingController _portadaBase64Controller;

  late bool _pendentRevisio;
  late bool _actiu;
  bool _guardant = false;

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
    _idiomaController = TextEditingController(text: llibre?.idioma ?? '');
    _paginesController = TextEditingController(
      text: llibre == null || llibre.pagines <= 0 ? '' : '${llibre.pagines}',
    );
    _etiquetesController = TextEditingController(
      text: (llibre?.etiquetes ?? const []).join(', '),
    );
    _sinopsiController = TextEditingController(text: llibre?.sinopsi ?? '');
    _portadaUrlController = TextEditingController(
      text: llibre?.portadaUrl ?? '',
    );
    _portadaLocalPathController = TextEditingController(
      text: llibre?.portadaLocalPath ?? '',
    );
    _portadaBase64Controller = TextEditingController(
      text: llibre?.portadaBase64 ?? '',
    );

    _pendentRevisio = llibre?.pendentRevisio ?? true;
    _actiu = llibre?.actiu ?? true;
  }

  @override
  void dispose() {
    _titolController.dispose();
    _subtitolController.dispose();
    _autorController.dispose();
    _editorialController.dispose();
    _isbnController.dispose();
    _anyPublicacioController.dispose();
    _idiomaController.dispose();
    _paginesController.dispose();
    _etiquetesController.dispose();
    _sinopsiController.dispose();
    _portadaUrlController.dispose();
    _portadaLocalPathController.dispose();
    _portadaBase64Controller.dispose();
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
      idioma: _idiomaController.text.trim(),
      pagines: int.tryParse(_paginesController.text.trim()) ?? 0,
      etiquetes: _etiquetesController.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      sinopsi: _sinopsiController.text.trim(),
      portadaUrl: _portadaUrlController.text.trim(),
      portadaLocalPath: _portadaLocalPathController.text.trim(),
      portadaBase64: _portadaBase64Controller.text.trim(),
      pendentRevisio: _pendentRevisio,
      actiu: _actiu,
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

  void _avisPortada() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.catalegPortadaPendentServidor)),
    );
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
                decoration: const InputDecoration(
                  labelText: AppTexts.titolLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escriu el títol del llibre.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitolController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegSubtitolLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _autorController,
                decoration: const InputDecoration(
                  labelText: AppTexts.autorLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escriu l’autor o autora.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _editorialController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegEditorialLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _isbnController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegIsbnLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _anyPublicacioController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegAnyPublicacioLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _idiomaController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegIdiomaLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paginesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: AppTexts.paginesLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _etiquetesController,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegEtiquetesLabel,
                  hintText: AppTexts.catalegEtiquetesHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sinopsiController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: AppTexts.catalegSinopsiLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _portadaUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL ${AppTexts.catalegPortadaLabel}',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _portadaLocalPathController,
                decoration: const InputDecoration(
                  labelText: 'Path local ${AppTexts.catalegPortadaLabel}',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _portadaBase64Controller,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Base64 ${AppTexts.catalegPortadaLabel}',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _avisPortada,
                  icon: const Icon(Icons.add_photo_alternate_rounded),
                  label: const Text('Afegir caràtula'),
                ),
              ),
              SwitchListTile.adaptive(
                value: _pendentRevisio,
                title: const Text(AppTexts.catalegPendentRevisio),
                onChanged: (value) {
                  setState(() {
                    _pendentRevisio = value;
                  });
                },
              ),
              SwitchListTile.adaptive(
                value: _actiu,
                title: Text(
                  _actiu ? AppTexts.catalegActiu : AppTexts.catalegInactiu,
                ),
                onChanged: (value) {
                  setState(() {
                    _actiu = value;
                  });
                },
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
