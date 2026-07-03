import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../widgets/joc_action_card.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import 'centre_classes_page.dart';
import 'centre_config_page.dart';
import 'centre_docents_page.dart';

class CentreHomePage extends StatelessWidget {
  const CentreHomePage({super.key});

  void _mostrarPendent(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.centreFuncionalitatPendent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: AppTexts.centreTitle,
      child: Column(
        children: [
          const SizedBox(height: 12),
          const JocHeader(
            icon: Icons.apartment_rounded,
            title: AppTexts.centreTitle,
            subtitle: AppTexts.centreSubtitle,
          ),
          const SizedBox(height: 34),
          Expanded(
            child: ListView(
              children: [
                JocActionCard(
                  icon: Icons.apartment_rounded,
                  title: AppTexts.centreConfigTitle,
                  subtitle: AppTexts.centreConfigSubtitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CentreConfigPage(),
                      ),
                    );
                  },
                ),
                JocActionCard(
                  icon: Icons.groups_rounded,
                  title: AppTexts.professorat,
                  subtitle: AppTexts.professoratSub,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CentreDocentsPage(),
                      ),
                    );
                  },
                ),
                JocActionCard(
                  icon: Icons.school_rounded,
                  title: AppTexts.grupsClasses,
                  subtitle: AppTexts.grupsClassesSub,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CentreClassesPage(),
                      ),
                    );
                  },
                ),
                JocActionCard(
                  icon: Icons.leaderboard_rounded,
                  title: AppTexts.ranquings,
                  subtitle: AppTexts.ranquingsSub,
                  onTap: () => _mostrarPendent(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
