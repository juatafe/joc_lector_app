import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/app_texts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.longText,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.privacyTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            _PrivacySection(
              title: 'Qui desenvolupa Joc Lector',
              content:
                  'Joc Lector és una aplicació desenvolupada per Juan Bautista Talens i Felis, professor de sistemes i aplicacions informàtiques i professor associat al Màster de Professorat de la Universitat Politècnica de València, amb finalitats educatives, docents i d’investigació sobre hàbits lectors, seguiment de lectures i motivació de l’alumnat.',
            ),
            _PrivacySection(
              title: 'On està allotjada l’aplicació',
              content:
                  'L’aplicació està allotjada en una infraestructura pròpia gestionada pel desenvolupador del projecte i utilitza un sistema segur de gestió de dades.\n\nJoc Lector no substitueix les plataformes oficials del centre ni els sistemes institucionals de gestió acadèmica. És una eina complementària per al seguiment lector i la dinamització educativa.',
            ),
            _PrivacySection(
              title: 'Per a què s’usen les dades',
              content:
                  'Les dades recollides s’utilitzen per a permetre l’accés de l’alumnat mitjançant codi de classe, gestionar el passaport lector, facilitar al professorat la revisió i validació de lectures, generar estadístiques educatives agregades i millorar l’aplicació amb finalitats d’investigació docent.',
            ),
            _PrivacySection(
              title: 'Quines dades es tracten',
              content:
                  'Es poden tractar dades com centre educatiu, classe, identificador intern de l’alumne/a, nom visible o àlies, llibres registrats, estat de lectura, ressenyes, valoracions, evidències, punts, reptes i dades bàsiques del professorat o de l’administrador TIC del centre.',
            ),
            _PrivacySection(
              title: 'Ressenyes i dades públiques',
              content:
                  'No es pretén publicar cap dada personal de l’alumnat. Les ressenyes públiques només es mostraran si han sigut validades pel professorat i marcades com a visibles públicament. No es mostraran noms complets de l’alumnat en la part pública.',
            ),
            _PrivacySection(
              title: 'Investigació i anonimització',
              content:
                  'Les dades utilitzades per a estadístiques o investigació seran tractades de forma agregada, anonimitzada o pseudonimitzada sempre que siga possible, evitant la identificació directa de l’alumnat.',
            ),
            _PrivacyContactSection(),
            _PrivacySection(
              title: 'Contacte',
              content:
                  'La participació en Joc Lector implica l’acceptació d’estes condicions d’ús i privacitat. Els centres educatius i el professorat hauran d’utilitzar l’aplicació d’acord amb la normativa vigent de protecció de dades i amb les instruccions internes del seu centre.',
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyContactSection extends StatelessWidget {
  const _PrivacyContactSection();

  Future<void> _obrirCorreu() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'juatafe@upv.es',
      queryParameters: const {'subject': 'Joc Lector - dades personals'},
    );

    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: const Text(
          'Com demanar l’esborrat de dades',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        children: [
          Text(
            'Les persones usuàries poden sol·licitar informació sobre les seues dades, demanar-ne la correcció o sol·licitar-ne la supressió.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _obrirCorreu,
              icon: const Icon(Icons.mail_outline_rounded),
              label: const Text('Escriure ací'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        children: [
          Text(content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
