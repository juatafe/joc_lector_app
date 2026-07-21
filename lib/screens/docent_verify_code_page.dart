import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/docent_auth_service.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/responsive_layout.dart';
import 'professor_home_page.dart';

class DocentVerifyCodePage extends StatefulWidget {
  const DocentVerifyCodePage({super.key, required this.email});

  final String email;

  @override
  State<DocentVerifyCodePage> createState() => _DocentVerifyCodePageState();
}

class _DocentVerifyCodePageState extends State<DocentVerifyCodePage> {
  final _codiController = TextEditingController();
  final _authService = const DocentAuthService();
  bool _verificant = false;
  bool _reenviant = false;

  @override
  void dispose() {
    _codiController.dispose();
    super.dispose();
  }

  Future<void> _verificar() async {
    final codi = _codiController.text.trim();

    if (codi.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.docentCodiBuit)));
      return;
    }

    setState(() {
      _verificant = true;
    });

    try {
      await _authService.verificarCodi(email: widget.email, codi: codi);

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProfessorHomePage()),
        (route) => route.isFirst,
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.docentCodiInvalid)));
    } finally {
      if (mounted) {
        setState(() {
          _verificant = false;
        });
      }
    }
  }

  Future<void> _reenviarCodi() async {
    setState(() {
      _reenviant = true;
    });

    try {
      await _authService.demanarCodi(widget.email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.docentCodiReenviat)),
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _reenviant = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      contentType: AppContentType.authentication,
      title: AppTexts.docentVerifyTitle,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: ListView(
        children: [
          JocHeader(
            icon: Icons.mark_email_read_rounded,
            title: AppTexts.docentVerifyTitle,
            subtitle: AppTexts.docentVerifySubtitle,
            compact: true,
          ),
          const SizedBox(height: 24),
          Text(
            widget.email,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codiController,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: AppTexts.docentCodiLabel,
              hintText: AppTexts.docentCodiHint,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.password_rounded),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _verificant ? null : _verificar,
            icon: _verificant
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login_rounded),
            label: const Text(AppTexts.docentEntrar),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _reenviant ? null : _reenviarCodi,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text(AppTexts.docentReenviarCodi),
          ),
        ],
      ),
    );
  }
}
