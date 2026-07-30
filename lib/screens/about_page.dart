import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.longText,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Quant a Joc Lector'),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: SelectableText(
                'Joc Lector · Versió 1.0.0\n\n'
                'Concepció, disseny i desenvolupament:\n'
                'Juan Bautista Talens Felis\n\n'
                'Copyright © 2026 Juan Bautista Talens Felis.\n\n'
                'Aplicació educativa desenvolupada per iniciativa personal. '
                'Durant la fase de desenvolupament i proves s’ha utilitzat '
                'infraestructura de xarxa de la Universitat Politècnica de València.\n\n'
                'Joc Lector no és, actualment, una aplicació oficial, patrocinada '
                'o avalada per la Universitat Politècnica de València ni per la '
                'Generalitat Valenciana.\n\n'
                'Els components de tercers continuen subjectes a les seues '
                'llicències respectives.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
