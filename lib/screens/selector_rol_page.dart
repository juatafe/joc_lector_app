import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../services/auth_storage_service.dart';
import '../widgets/role_card.dart';
import 'about_page.dart';
import 'alumne_passaport_entry_page.dart';
import 'centre_access_page.dart';
import 'docent_login_page.dart';
import 'escola_publica_page.dart';
import 'privacy_policy_page.dart';
import 'professor_home_page.dart';

class SelectorRolPage extends StatelessWidget {
  const SelectorRolPage({super.key});

  static const _cream = Color(0xFFF7F3E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;

            return Stack(
              children: [
                const _DecoracioFons(),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 40 : 22,
                        vertical: 20,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  const SizedBox(height: 24),
                                  const _Capcalera(),
                                  const SizedBox(height: 28),
                                  const _IlustracioLectora(),
                                  const SizedBox(height: 18),
                                  const _ProjecteInfo(),
                                  const SizedBox(height: 22),
                                  _RoleButtons(),
                                  const SizedBox(height: 10),
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const PrivacyPolicyPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.privacy_tip_rounded),
                                    label: const Text(AppTexts.privacyObrir),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const AboutPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.info_outline_rounded,
                                    ),
                                    label: const Text('Quant a Joc Lector'),
                                  ),
                                  const SizedBox(height: 22),
                                  const _Peu(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const _CompteButton(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProjecteInfo extends StatelessWidget {
  const _ProjecteInfo();

  static const _green = Color(0xFF2F7D4F);
  static const _darkGreen = Color(0xFF123D2A);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _green.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _green.withValues(alpha: 0.12),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: _green,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppTexts.projecteTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: _darkGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppTexts.projecteText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EscolaPublicaPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.campaign_rounded),
                  label: const Text(AppTexts.projecteManifestButton),
                  style: TextButton.styleFrom(
                    foregroundColor: _green,
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Capcalera extends StatelessWidget {
  const _Capcalera();

  static const _green = Color(0xFF2F7D4F);
  static const _darkGreen = Color(0xFF123D2A);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.menu_book_rounded, size: 82, color: _green),
        const SizedBox(height: 16),
        Text(
          'Joc Lector',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: _darkGreen,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Llig, descobreix, aprén i gaudeix.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tria el teu rol i comença l\'aventura.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
        ),
      ],
    );
  }
}

class _IlustracioLectora extends StatelessWidget {
  const _IlustracioLectora();

  static const _green = Color(0xFF2F7D4F);
  static const _yellow = Color(0xFFFFD75E);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 22,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _yellow.withValues(alpha: 0.65),
                    _yellow.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 42,
            left: 48,
            child: _Fulla(width: 42, height: 78, angle: -0.35),
          ),
          Positioned(
            bottom: 48,
            left: 88,
            child: _Fulla(width: 34, height: 64, angle: 0.25),
          ),
          Positioned(
            bottom: 42,
            right: 48,
            child: _Fulla(width: 42, height: 78, angle: 0.35),
          ),
          Positioned(
            bottom: 50,
            right: 92,
            child: _Fulla(width: 34, height: 64, angle: -0.25),
          ),
          Positioned(
            bottom: 32,
            child: Container(
              width: 260,
              height: 92,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(60),
                  bottomRight: Radius.circular(60),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 46,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.rotate(
                  angle: -0.08,
                  child: Container(
                    width: 126,
                    height: 74,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF3C7),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomLeft: Radius.circular(34),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: const _LiniesPagina(),
                  ),
                ),
                const SizedBox(width: 2),
                Transform.rotate(
                  angle: 0.08,
                  child: Container(
                    width: 126,
                    height: 74,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF3C7),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(34),
                        topLeft: Radius.circular(8),
                      ),
                    ),
                    child: const _LiniesPagina(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 28,
            child: Container(
              width: 56,
              height: 10,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const Positioned(
            top: 16,
            left: 76,
            child: Icon(Icons.star_rounded, color: _yellow, size: 30),
          ),
          const Positioned(
            top: 28,
            right: 80,
            child: Icon(Icons.auto_awesome_rounded, color: _yellow, size: 24),
          ),
          Positioned(top: 84, left: 28, child: _Nuvol()),
          Positioned(top: 70, right: 22, child: _Nuvol(width: 58)),
        ],
      ),
    );
  }
}

class _RoleButtons extends StatelessWidget {
  const _RoleButtons();

  Future<void> _obrirEspaiDocent(BuildContext context) async {
    final session = await AuthStorageService.carregarSessio();

    if (!context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => session == null
            ? const DocentLoginPage()
            : const ProfessorHomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoleCard(
          primary: true,
          icon: Icons.menu_book_rounded,
          title: AppTexts.entrarPassaport,
          subtitle: AppTexts.entrarPassaportSub,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AlumnePassaportEntryPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        RoleCard(
          icon: Icons.fact_check_rounded,
          title: AppTexts.espaiDocent,
          subtitle: AppTexts.espaiDocentSub,
          onTap: () => _obrirEspaiDocent(context),
        ),
        const SizedBox(height: 14),
        RoleCard(
          icon: Icons.apartment_rounded,
          title: AppTexts.administrarCentre,
          subtitle: AppTexts.administrarCentreSub,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CentreAccessPage()));
          },
        ),
      ],
    );
  }
}

class _Peu extends StatelessWidget {
  const _Peu();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.favorite_rounded, color: Color(0xFF2F7D4F), size: 22),
        const SizedBox(height: 6),
        Text(
          AppTexts.peuSelector,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: const Color(0xFF2F7D4F),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DecoracioFons extends StatelessWidget {
  const _DecoracioFons();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -70,
          left: -80,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB7D7A8).withValues(alpha: 0.35),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          right: -70,
          child: Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB7D7A8).withValues(alpha: 0.28),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompteButton extends StatelessWidget {
  const _CompteButton();

  Future<void> _obrirCompte(BuildContext context) async {
    final session = await AuthStorageService.carregarSessio();

    if (!context.mounted) return;

    final desti = await showModalBottomSheet<_CompteDesti>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            children: [
              ListTile(
                leading: const Icon(Icons.menu_book_rounded),
                title: const Text(AppTexts.entrarPassaport),
                subtitle: const Text(AppTexts.entrarPassaportSub),
                onTap: () => Navigator.of(context).pop(_CompteDesti.alumne),
              ),
              ListTile(
                leading: const Icon(Icons.co_present_rounded),
                title: Text(
                  session == null
                      ? AppTexts.docentLoginTitle
                      : AppTexts.espaiDocentTitle,
                ),
                subtitle: Text(session?.email ?? AppTexts.docentLoginSubtitle),
                onTap: () => Navigator.of(context).pop(_CompteDesti.docent),
              ),
              ListTile(
                leading: const Icon(Icons.apartment_rounded),
                title: const Text(AppTexts.administrarCentre),
                subtitle: const Text(AppTexts.administrarCentreSub),
                onTap: () => Navigator.of(context).pop(_CompteDesti.centre),
              ),
            ],
          ),
        );
      },
    );

    if (!context.mounted || desti == null) return;

    final page = switch (desti) {
      _CompteDesti.alumne => const AlumnePassaportEntryPage(),
      _CompteDesti.docent =>
        session == null ? const DocentLoginPage() : const ProfessorHomePage(),
      _CompteDesti.centre => const CentreAccessPage(),
    };

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 76,
      right: 26,
      child: Material(
        color: Colors.white.withValues(alpha: 0.82),
        shape: const CircleBorder(),
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        child: IconButton(
          onPressed: () => _obrirCompte(context),
          tooltip: AppTexts.docentLoginTitle,
          icon: const Icon(
            Icons.person_outline_rounded,
            color: Color(0xFF2F7D4F),
            size: 34,
          ),
          style: IconButton.styleFrom(
            fixedSize: const Size(64, 64),
            shape: const CircleBorder(),
          ),
        ),
      ),
    );
  }
}

enum _CompteDesti { alumne, docent, centre }

class _Fulla extends StatelessWidget {
  const _Fulla({
    required this.width,
    required this.height,
    required this.angle,
  });

  final double width;
  final double height;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          color: Color(0xFF7FB069),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(999),
            topRight: Radius.circular(999),
            bottomLeft: Radius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _LiniesPagina extends StatelessWidget {
  const _LiniesPagina();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 12),
      child: Column(
        children: List.generate(
          4,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 7),
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFE3C77E).withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

class _Nuvol extends StatelessWidget {
  const _Nuvol({this.width = 70});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 0.42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
