import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/docent_auth_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/responsive_layout.dart';
import 'docent_verify_code_page.dart';
import 'professor_access_request_page.dart';

class DocentLoginPage extends StatefulWidget {
  const DocentLoginPage({super.key});

  @override
  State<DocentLoginPage> createState() => _DocentLoginPageState();
}

class _DocentLoginPageState extends State<DocentLoginPage> {
  final _emailController = TextEditingController();
  final _authService = const DocentAuthService();
  bool _enviant = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.docentEmailInvalid)),
      );
      return;
    }

    setState(() {
      _enviant = true;
    });

    try {
      await _authService.demanarCodi(email);

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DocentVerifyCodePage(email: email)),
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
      ).showSnackBar(const SnackBar(content: Text(AppTexts.docentLoginError)));
    } finally {
      if (mounted) {
        setState(() {
          _enviant = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      contentType: AppContentType.authentication,
      title: AppTexts.docentLoginTitle,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: ListView(
        children: [
          const JocHeader(
            icon: Icons.co_present_rounded,
            title: AppTexts.docentLoginTitle,
            subtitle: AppTexts.docentLoginSubtitle,
            compact: true,
          ),
          const SizedBox(height: 24),
          Card(
            color: JocColors.card,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentEmailLabel,
                  hintText: AppTexts.docentEmailHint,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.mail_rounded),
                ),
              ),
            ),
          ),
          if (!ApiConfig.teBackendConfigurat) ...[
            const SizedBox(height: 10),
            Text(
              AppTexts.docentModeDemo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: JocColors.info,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _enviant ? null : _continuar,
              icon: _enviant
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: const Text(AppTexts.docentEnviarCodi),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppTexts.docentBackendInfo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: JocColors.info,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            color: JocColors.card,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(AppTexts.docentSenseAccesInfo),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfessorAccessRequestPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.how_to_reg_rounded),
                    label: const Text(AppTexts.docentSolicitarAcces),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
