import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/centre_admin_auth_storage_service.dart';
import 'centre_admin_login_page.dart';
import 'centre_admin_panel_page.dart';
import 'centre_register_page.dart';
import 'privacy_policy_page.dart';

class CentreAccessPage extends StatelessWidget {
  const CentreAccessPage({super.key});

  Future<void> _obrirAdministracio(BuildContext context) async {
    final sessio = await CentreAdminAuthStorageService.carregarSessio();

    if (!context.mounted) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => sessio == null
            ? const CentreAdminLoginPage()
            : const CentreAdminPanelPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.authentication,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.administrarCentre),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.apartment_rounded,
                size: 80,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 20),
              Text(
                AppTexts.administrarCentre,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(AppTexts.centreEducatiuSub, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.app_registration_rounded),
                  title: const Text(AppTexts.registrarCentre),
                  subtitle: const Text(AppTexts.registrarCentreSub),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final missatge = await Navigator.of(context).push<String>(
                      MaterialPageRoute(
                        builder: (_) => const CentreRegisterPage(),
                      ),
                    );

                    if (!context.mounted ||
                        missatge == null ||
                        missatge.isEmpty) {
                      return;
                    }

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(missatge)));
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded),
                  title: const Text(AppTexts.entrarComAdministradorTic),
                  subtitle: const Text(AppTexts.administrarCentreSub),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _obrirAdministracio(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
