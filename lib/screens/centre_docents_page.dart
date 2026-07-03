import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/centre_lector.dart';
import '../models/docent_centre.dart';
import '../services/centre_storage_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';

class CentreDocentsPage extends StatefulWidget {
  const CentreDocentsPage({super.key});

  @override
  State<CentreDocentsPage> createState() => _CentreDocentsPageState();
}

class _CentreDocentsPageState extends State<CentreDocentsPage> {
  CentreLector? _centre;
  List<DocentCentre> _docents = [];
  bool _carregant = true;

  @override
  void initState() {
    super.initState();
    _carregarDades();
  }

  Future<void> _carregarDades() async {
    final centre = await CentreStorageService.carregarCentre();
    final docents = await CentreStorageService.carregarDocents();

    if (!mounted) return;

    setState(() {
      _centre = centre;
      _docents = docents;
      _carregant = false;
    });
  }

  Future<void> _afegirDocent() async {
    final centre = _centre;

    if (centre == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centrePrimerConfigura)),
      );
      return;
    }

    final docent = await showDialog<DocentCentre>(
      context: context,
      builder: (_) => _DocentDialog(centreId: centre.id),
    );

    if (docent == null) {
      return;
    }

    await CentreStorageService.afegirDocent(docent);
    await _carregarDades();
  }

  Future<void> _canviarActiu(DocentCentre docent) async {
    await CentreStorageService.actualitzarDocent(
      docent.copyWith(actiu: !docent.actiu),
    );
    await _carregarDades();
  }

  Future<void> _eliminarDocent(DocentCentre docent) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppTexts.docentEliminar),
        content: Text('${AppTexts.docentEliminar}?\n\n${docent.nom}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppTexts.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppTexts.docentEliminar),
          ),
        ],
      ),
    );

    if (confirmar != true) {
      return;
    }

    await CentreStorageService.eliminarDocent(docent.id);
    await _carregarDades();
  }

  Widget _xip(String text, Color color, IconData icon) {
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
    return JocPage(
      title: AppTexts.centreDocentsTitle,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _afegirDocent,
        backgroundColor: JocColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text(AppTexts.docentAfegir),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const JocHeader(
                  icon: Icons.groups_rounded,
                  title: AppTexts.centreDocentsTitle,
                  subtitle: AppTexts.centreDocentsSubtitle,
                  compact: true,
                ),
                const SizedBox(height: 16),
                if (_docents.isEmpty)
                  const Card(
                    color: JocColors.card,
                    elevation: 0,
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(AppTexts.centreSenseDocents),
                    ),
                  )
                else
                  ..._docents.map(
                    (docent) => Card(
                      color: JocColors.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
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
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: docent.actiu
                                      ? JocColors.green
                                      : JocColors.info,
                                  foregroundColor: Colors.white,
                                  child: const Icon(Icons.person_rounded),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        docent.nom,
                                        style: const TextStyle(
                                          color: JocColors.darkGreen,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(docent.email),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: docent.actiu,
                                  onChanged: (_) => _canviarActiu(docent),
                                ),
                                IconButton(
                                  onPressed: () => _eliminarDocent(docent),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                  tooltip: AppTexts.docentEliminar,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _xip(
                                  docent.rolEtiqueta,
                                  JocColors.green,
                                  Icons.badge_rounded,
                                ),
                                _xip(
                                  docent.emailValidat
                                      ? AppTexts.docentCorreuValidat
                                      : AppTexts.docentCorreuPendent,
                                  docent.emailValidat
                                      ? JocColors.green
                                      : JocColors.warning,
                                  Icons.mark_email_read_rounded,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 84),
              ],
            ),
    );
  }
}

class _DocentDialog extends StatefulWidget {
  const _DocentDialog({required this.centreId});

  final String centreId;

  @override
  State<_DocentDialog> createState() => _DocentDialogState();
}

class _DocentDialogState extends State<_DocentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  String _rol = DocentCentreRol.docent;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final id = 'docent_${DateTime.now().millisecondsSinceEpoch}';

    Navigator.of(context).pop(
      DocentCentre(
        id: id,
        centreId: widget.centreId,
        nom: _nomController.text.trim(),
        email: _emailController.text.trim(),
        rol: _rol,
        emailValidat: false,
        actiu: true,
        dataAlta: DateTime.now().toIso8601String(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppTexts.docentAfegir),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentNomLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppTexts.docentNomObligatori;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentEmailLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.mail_rounded),
                ),
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return AppTexts.docentEmailInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _rol,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentRolLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge_rounded),
                ),
                items: DocentCentreRol.tots.map((rol) {
                  return DropdownMenuItem(
                    value: rol,
                    child: Text(DocentCentreRol.etiqueta(rol)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _rol = value;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppTexts.cancelar),
        ),
        FilledButton(
          onPressed: _guardar,
          child: const Text(AppTexts.docentGuardar),
        ),
      ],
    );
  }
}
