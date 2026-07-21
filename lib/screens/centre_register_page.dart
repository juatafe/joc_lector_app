import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/institucional_odoo_service.dart';
import '../services/privacy_consent_service.dart';
import 'privacy_policy_page.dart';

class CentreRegisterPage extends StatefulWidget {
  const CentreRegisterPage({super.key});

  @override
  State<CentreRegisterPage> createState() => _CentreRegisterPageState();
}

class _CentreRegisterPageState extends State<CentreRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomCentreController = TextEditingController();
  final _correuOficialController = TextEditingController();
  final _municipiController = TextEditingController();
  final _nomTicController = TextEditingController();
  final _emailTicController = TextEditingController();

  final _service = InstitucionalOdooService();
  bool _enviant = false;
  bool _acceptaPrivacitat = false;
  String _privacyVersion = PrivacyConsentService.defaultPrivacyVersion;

  @override
  void initState() {
    super.initState();
    _carregarPrivacyVersion();
  }

  @override
  void dispose() {
    _nomCentreController.dispose();
    _correuOficialController.dispose();
    _municipiController.dispose();
    _nomTicController.dispose();
    _emailTicController.dispose();
    super.dispose();
  }

  bool _esCorreuEduGvaValid(String email) {
    final regex = RegExp(r'^\d{8}@edu\.gva\.es$');
    return regex.hasMatch(email.trim().toLowerCase());
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptaPrivacitat) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.privacyAcceptarObligatori)),
      );
      return;
    }

    final correuOficial = _correuOficialController.text.trim().toLowerCase();

    if (!_esCorreuEduGvaValid(correuOficial)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.registreCentreCorreuNoValid)),
      );
      return;
    }

    setState(() {
      _enviant = true;
    });

    try {
      final version = await _carregarPrivacyVersion();

      await PrivacyConsentService.registrarAcceptacio(version: version);

      final data = await _service.registrarCentre(
        nomCentre: _nomCentreController.text,
        correuOficial: correuOficial,
        municipi: _municipiController.text,
        nomTic: _nomTicController.text,
        emailTic: _emailTicController.text,
        privacyAccepted: true,
        privacyVersion: version,
      );

      if (!mounted) return;

      final ok = data['ok'] == true;
      final errorCode = _errorCode(data);
      final duplicat =
          data['duplicat'] == true ||
          errorCode == 'centre_already_registered' ||
          data['already_exists'] == true ||
          data['status'] == 'duplicat';

      if (duplicat) {
        final contacteTic =
            (data['tic_email'] ??
                    data['email_tic'] ??
                    data['contacte_tic'] ??
                    _errorMap(data)['tic_email'] ??
                    '')
                .toString()
                .trim();

        final missatgeBase = AppTexts.registreCentreJaExisteixDetallat;
        final missatge = contacteTic.isEmpty
            ? missatgeBase
            : '$missatgeBase\n${AppTexts.registreCentreContacteTic} $contacteTic';

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(missatge)));
        return;
      }

      if (!ok) {
        final missatgeServidor = _messageBackend(data);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missatgeServidor.isEmpty
                  ? AppTexts.registreCentreErrorGeneric
                  : missatgeServidor,
            ),
          ),
        );
        return;
      }

      final missatgeExit = (data['message'] ?? '').toString().trim().isNotEmpty
          ? data['message'].toString().trim()
          : AppTexts.registreCentreCreatOk;

      Navigator.of(context).pop(missatgeExit);
    } on ApiClientException catch (error) {
      if (!mounted) return;

      final missatge = error.message.trim().isEmpty
          ? AppTexts.registreCentreErrorGeneric
          : error.message;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(missatge)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.registreCentreErrorGeneric)),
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

  String _errorCode(Map<String, dynamic> data) {
    return (data['error_code'] ?? _errorMap(data)['code'] ?? '').toString();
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

    final errorMessage = (_errorMap(data)['message'] ?? '').toString().trim();
    if (errorMessage.isNotEmpty) {
      return errorMessage;
    }

    final errorDetail = (_errorMap(data)['detail'] ?? '').toString().trim();
    if (errorDetail.isNotEmpty) {
      return errorDetail;
    }

    return '';
  }

  Map<String, dynamic> _errorMap(Map<String, dynamic> data) {
    final error = data['error'];

    if (error is Map) {
      return Map<String, dynamic>.from(error);
    }

    return const {};
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.form,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.registrarCentre),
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
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nomCentreController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreNomCentre,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppTexts.campObligatori;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _correuOficialController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreCorreuOficial,
                    hintText: '12345678@edu.gva.es',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppTexts.campObligatori;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _municipiController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreMunicipi,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppTexts.campObligatori;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomTicController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreNomTic,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppTexts.campObligatori;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailTicController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreEmailTic,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppTexts.campObligatori;
                    }
                    if (!value.contains('@')) {
                      return AppTexts.emailNoValid;
                    }
                    return null;
                  },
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
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _enviant ? null : _registrar,
                  icon: _enviant
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.app_registration_rounded),
                  label: const Text(AppTexts.registrarCentre),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
