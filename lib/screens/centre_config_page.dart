import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/centre_lector.dart';
import '../services/centre_storage_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';

class CentreConfigPage extends StatefulWidget {
  const CentreConfigPage({super.key});

  @override
  State<CentreConfigPage> createState() => _CentreConfigPageState();
}

class _CentreConfigPageState extends State<CentreConfigPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _codiController = TextEditingController();
  final _poblacioController = TextEditingController();
  final _dominiController = TextEditingController();

  CentreLector? _centreActual;
  bool _carregant = true;
  bool _ranquingPublicActiu = false;

  @override
  void initState() {
    super.initState();
    _carregarCentre();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _codiController.dispose();
    _poblacioController.dispose();
    _dominiController.dispose();
    super.dispose();
  }

  Future<void> _carregarCentre() async {
    final centre = await CentreStorageService.carregarCentre();

    if (!mounted) return;

    if (centre != null) {
      _nomController.text = centre.nom;
      _codiController.text = centre.codi;
      _poblacioController.text = centre.poblacio;
      _dominiController.text = centre.emailDomini;
      _ranquingPublicActiu = centre.ranquingPublicActiu;
    }

    setState(() {
      _centreActual = centre;
      _carregant = false;
    });
  }

  Future<void> _guardarCentre() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final ara = DateTime.now().toIso8601String();
    final centre = CentreLector(
      id:
          _centreActual?.id ??
          'centre_${DateTime.now().millisecondsSinceEpoch}',
      nom: _nomController.text.trim(),
      codi: _codiController.text.trim().toUpperCase(),
      poblacio: _poblacioController.text.trim(),
      emailDomini: _dominiController.text.trim(),
      actiu: true,
      ranquingPublicActiu: _ranquingPublicActiu,
      dataCreacio: _centreActual?.dataCreacio ?? ara,
    );

    await CentreStorageService.guardarCentre(centre);

    if (!mounted) return;

    setState(() {
      _centreActual = centre;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppTexts.centreGuardat)));

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: AppTexts.centreConfigTitle,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                children: [
                  const JocHeader(
                    icon: Icons.apartment_rounded,
                    title: AppTexts.centreConfigTitle,
                    subtitle: AppTexts.centreConfigSubtitle,
                    compact: true,
                  ),
                  const SizedBox(height: 18),
                  Card(
                    color: JocColors.card,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: JocColors.green.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nomController,
                            decoration: const InputDecoration(
                              labelText: AppTexts.centreNomLabel,
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.school_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppTexts.centreNomObligatori;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _codiController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: AppTexts.centreCodiLabel,
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.tag_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return AppTexts.centreCodiObligatori;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _poblacioController,
                            decoration: const InputDecoration(
                              labelText: AppTexts.centrePoblacioLabel,
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.location_city_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _dominiController,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: AppTexts.centreDominiLabel,
                              hintText: 'iesexemple.es',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(AppTexts.centreRanquingPublic),
                            subtitle: const Text(
                              AppTexts.centreRanquingPublicSub,
                            ),
                            value: _ranquingPublicActiu,
                            onChanged: (value) {
                              setState(() {
                                _ranquingPublicActiu = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _guardarCentre,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(AppTexts.centreGuardar),
                  ),
                ],
              ),
            ),
    );
  }
}
