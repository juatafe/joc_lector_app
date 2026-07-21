import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';

class EscolaPublicaPage extends StatelessWidget {
  const EscolaPublicaPage({super.key});

  static const _cream = Color(0xFFF7F3E8);
  static const _darkGreen = Color(0xFF123D2A);

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text(AppTexts.escolaPublicaTitle),
        backgroundColor: _cream,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            const _PublicSchoolHero(),
            const SizedBox(height: 18),
            ...AppTexts.escolaPublicaParagraphs.map(
              (paragraph) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  paragraph,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.black87,
                    height: 1.36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppTexts.escolaPublicaFinal,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _darkGreen,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PublicSchoolHero extends StatelessWidget {
  const _PublicSchoolHero();

  static const _green = Color(0xFF38A832);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            AppTexts.escolaPublicaTitle.toUpperCase(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 200,
            height: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/escola_publica.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppTexts.escolaPublicaSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTexts.escolaPublicaIdioma,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.black54,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
