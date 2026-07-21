import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import 'selector_rol_page.dart';

class ProfessorAccessPendingPage extends StatelessWidget {
  const ProfessorAccessPendingPage({
    super.key,
    required this.centreNom,
    required this.emailProfessor,
  });

  final String centreNom;
  final String emailProfessor;

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.authentication,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.professorSolicitudPendentTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.mark_email_read_rounded,
                size: 92,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 24),
              Text(
                AppTexts.professorSolicitudPendentTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                centreNom.trim().isEmpty
                    ? AppTexts.professorSolicitudPendentSub
                    : '${AppTexts.professorSolicitudPendentSub}\n$centreNom',
                textAlign: TextAlign.center,
              ),
              if (emailProfessor.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  emailProfessor.trim(),
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              ],
              const SizedBox(height: 24),
              const Text(
                AppTexts.professorSolicitudOk,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                AppTexts.professorFluxInfo,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SelectorRolPage()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.home_rounded),
                label: const Text('Tornar a l’inici'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
