import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/centre_admin_auth_storage_service.dart';
import '../services/institucional_odoo_service.dart';
import 'centre_admin_panel_page.dart';

class CentreAdminLoginPage extends StatefulWidget {
  const CentreAdminLoginPage({super.key});

  @override
  State<CentreAdminLoginPage> createState() => _CentreAdminLoginPageState();
}

class _CentreAdminLoginPageState extends State<CentreAdminLoginPage> {
  final _correuController = TextEditingController();
  final _codiController = TextEditingController();
  final _service = InstitucionalOdooService();
  bool _carregant = false;

  void _mostrarErrorLogin({String? missatgeServidor}) {
    final missatgeServidorNet = (missatgeServidor ?? '').trim();
    final base = missatgeServidorNet.isEmpty
        ? AppTexts.centreAdminLoginError
        : missatgeServidorNet;

    final missatge = '$base\n${AppTexts.centreAdminCodiInvalidatHint}';

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(missatge)));
  }

  @override
  void dispose() {
    _correuController.dispose();
    _codiController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final correu = _correuController.text.trim().toLowerCase();
    final codi = _codiController.text.trim();

    if (correu.isEmpty || codi.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    setState(() {
      _carregant = true;
    });

    try {
      final session = await _service.loginAdminCentre(
        correuOficial: correu,
        codiAdministracio: codi,
      );

      await _service.carregarDadesCentreAdmin(tokenAdmin: session.token);
      await CentreAdminAuthStorageService.guardarSessio(session);

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CentreAdminPanelPage()),
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;

      _mostrarErrorLogin(missatgeServidor: error.message);
    } catch (_) {
      if (!mounted) return;

      _mostrarErrorLogin();
    } finally {
      if (mounted) {
        setState(() {
          _carregant = false;
        });
      }
    }
  }

  Future<void> _reenviarCodi() async {
    final correu = _correuController.text.trim().toLowerCase();

    if (correu.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    try {
      await _service.reenviarCodiAdmin(correuOficial: correu);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminCodiReenviat)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminReenviarError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.authentication,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.administrarCentre),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              TextField(
                controller: _correuController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: AppTexts.registreCorreuOficial,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codiController,
                decoration: const InputDecoration(
                  labelText: AppTexts.codiAdministracioCentre,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _carregant ? null : _entrar,
                icon: _carregant
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login_rounded),
                label: const Text(AppTexts.entrarAdministracioCentre),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _reenviarCodi,
                child: const Text(AppTexts.reenviarCodiAdministracio),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
