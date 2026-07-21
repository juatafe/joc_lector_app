import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/centre_lector.dart';
import '../services/api_client.dart';
import '../services/institucional_odoo_service.dart';
import '../services/privacy_consent_service.dart';
import 'centre_register_page.dart';
import 'professor_access_pending_page.dart';
import 'privacy_policy_page.dart';

class ProfessorAccessRequestPage extends StatefulWidget {
  const ProfessorAccessRequestPage({super.key});

  @override
  State<ProfessorAccessRequestPage> createState() =>
      _ProfessorAccessRequestPageState();
}

class _ProfessorAccessRequestPageState
    extends State<ProfessorAccessRequestPage> {
  final _buscarController = TextEditingController();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _service = InstitucionalOdooService();
  Timer? _debounceBuscar;
  int _cercaActual = 0;

  bool _carregant = false;
  bool _enviant = false;
  bool _acceptaPrivacitat = false;
  String _privacyVersion = PrivacyConsentService.defaultPrivacyVersion;
  List<CentreLector> _resultats = [];
  CentreLector? _centreSeleccionat;

  @override
  void initState() {
    super.initState();
    _buscarController.addListener(_programarCerca);
    _carregarPrivacyVersion();
  }

  @override
  void dispose() {
    _debounceBuscar?.cancel();
    _buscarController.removeListener(_programarCerca);
    _buscarController.dispose();
    _nomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _buscarCentres() async {
    final text = _buscarController.text.trim();
    final cercaId = ++_cercaActual;

    if (text.isEmpty) {
      setState(() {
        _resultats = [];
        _centreSeleccionat = null;
      });
      return;
    }

    setState(() {
      _carregant = true;
    });

    try {
      final resultats = await _service.buscarCentres(text: text);

      if (!mounted) return;
      if (cercaId != _cercaActual) return;

      setState(() {
        _resultats = resultats;
        if (resultats.isEmpty) {
          _centreSeleccionat = null;
        }
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.professorBuscarCentresError)),
      );
    } finally {
      if (mounted && cercaId == _cercaActual) {
        setState(() {
          _carregant = false;
        });
      }
    }
  }

  void _programarCerca() {
    _debounceBuscar?.cancel();

    final text = _buscarController.text.trim();

    if (text.isEmpty) {
      _cercaActual++;
      setState(() {
        _resultats = [];
        _centreSeleccionat = null;
        _carregant = false;
      });
      return;
    }

    _debounceBuscar = Timer(const Duration(milliseconds: 450), _buscarCentres);
  }

  Future<void> _enviarSolicitud() async {
    final centre = _centreSeleccionat;

    if (centre == null ||
        _nomController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    if (!_emailController.text.trim().contains('@')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.emailNoValid)));
      return;
    }

    if (!_acceptaPrivacitat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.privacyAcceptarObligatori)),
      );
      return;
    }

    setState(() {
      _enviant = true;
    });

    try {
      final version = await _carregarPrivacyVersion();

      await PrivacyConsentService.registrarAcceptacio(version: version);

      final data = await _service.solicitarAccesProfessor(
        centreId: centre.id,
        nomProfessor: _nomController.text,
        emailProfessor: _emailController.text,
        privacyAccepted: true,
        privacyVersion: version,
      );

      if (!mounted) return;

      final ok = data['ok'] == true;

      if (!ok) {
        final missatge = _messageBackend(data);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missatge.isEmpty ? AppTexts.professorSolicitudError : missatge,
            ),
          ),
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProfessorAccessPendingPage(
            centreNom: centre.nom,
            emailProfessor: _emailController.text,
          ),
        ),
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message.trim().isEmpty
                ? AppTexts.professorSolicitudError
                : error.message,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.professorSolicitudError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enviant = false;
        });
      }
    }
  }

  Future<String> _carregarPrivacyVersion() async {
    final versio = await _service.obtenirVersioPrivacitatActiva();

    if (!mounted) {
      return versio;
    }

    setState(() {
      _privacyVersion = versio;
    });

    return versio;
  }

  String _messageBackend(Map<String, dynamic> data) {
    final message = (data['message'] ?? '').toString().trim();
    if (message.isNotEmpty) {
      return message;
    }

    final detail = (data['detail'] ?? '').toString().trim();
    if (detail.isNotEmpty) {
      return detail;
    }

    final error = data['error'];
    if (error is Map) {
      final errorMessage = (error['message'] ?? '').toString().trim();
      if (errorMessage.isNotEmpty) {
        return errorMessage;
      }

      final errorDetail = (error['detail'] ?? '').toString().trim();
      if (errorDetail.isNotEmpty) {
        return errorDetail;
      }
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.form,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.socProfessor),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
              );
            },
            icon: const Icon(Icons.privacy_tip_rounded),
            tooltip: AppTexts.privacyObrir,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              TextField(
                controller: _buscarController,
                decoration: const InputDecoration(
                  labelText: AppTexts.professorBuscarCentre,
                  hintText: AppTexts.professorBuscarCentreHint,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _carregant
                    ? null
                    : () {
                        _debounceBuscar?.cancel();
                        _buscarCentres();
                      },
                icon: _carregant
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search_rounded),
                label: const Text(AppTexts.professorBuscarCentreAccio),
              ),
              const SizedBox(height: 12),
              if (_resultats.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(AppTexts.professorSenseCentre),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CentreRegisterPage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.app_registration_rounded),
                          label: const Text(AppTexts.registrarCentre),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._resultats.map(
                  (centre) => Card(
                    child: ListTile(
                      leading: Icon(
                        _centreSeleccionat?.id == centre.id
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: _centreSeleccionat?.id == centre.id
                            ? const Color(0xFF3F7D58)
                            : Colors.grey.shade600,
                      ),
                      title: Text(centre.nom),
                      subtitle: Text(
                        '${centre.poblacio.isEmpty ? '-' : centre.poblacio} · ${centre.codi}',
                      ),
                      onTap: () {
                        setState(() {
                          _centreSeleccionat = centre;
                        });
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentNomLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentEmailLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              CheckboxListTile(
                value: _acceptaPrivacitat,
                onChanged: (value) {
                  setState(() {
                    _acceptaPrivacitat = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text(AppTexts.privacyAcceptarCheck),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text(AppTexts.privacyLlegir),
                ),
              ),
              if (_privacyVersion.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Versió de privacitat: $_privacyVersion',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _enviant ? null : _enviarSolicitud,
                icon: _enviant
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: const Text(AppTexts.professorEnviarSolicitud),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
