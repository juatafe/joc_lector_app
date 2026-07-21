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
            _PrivacyIntro(),
            _PrivacySection(
              title: '1. Qui és responsable del tractament',
              content:
                  'El centre educatiu que activa i utilitza Joc Lector és el responsable del tractament en l’àmbit de la seua activitat educativa. El centre decidix quines classes utilitzen l’aplicació, quin professorat hi té accés i durant quant de temps es conserva la informació.\n\nLes dades de contacte específiques del centre i del seu delegat o delegada de protecció de dades han de ser facilitades pel mateix centre.',
            ),
            _PrivacySection(
              title: '2. Qui presta el servici tècnic',
              content:
                  'Joc Lector ha sigut desenvolupat per Juan Bautista Talens Felis amb finalitat educativa. Quan un centre utilitza la plataforma, el prestador tècnic tracta les dades per compte del centre i únicament per a prestar, mantindre i protegir el servici, d’acord amb les instruccions del centre i amb el contracte corresponent d’encàrrec del tractament.\n\nContacte tècnic: joc-lector@provestalens.es.',
            ),
            _PrivacySection(
              title: '3. Com accedix l’alumnat',
              content:
                  'L’alumnat no inicia sessió amb Google, Microsoft, identitat digital ni correu institucional. Accedix mitjançant un codi de classe, un codi individual i un pseudònim lector generat per l’aplicació.\n\nJoc Lector no demana nom, cognoms, DNI, correu, telèfon, fotografia, adreça ni compte institucional. El professor o el centre conserva fora de la plataforma, separadament i de manera segura, la correspondència entre els codis i l’alumnat real.',
            ),
            _PrivacySection(
              title: '4. Quines dades es tracten',
              content:
                  'De l’alumnat es tracten, associades al pseudònim lector: llibres i lectures, pàgines, ressenyes, evidències, estat de revisió, valoracions docents, punts, reptes, progrés i dates de registre i validació. Són dades personals pseudonimitzades, encara que no continguen identificadors directes.\n\nDel professorat es tracten nom i cognoms, correu professional, centre, rol i permisos, accions de validació i assistència docent, i informació tècnica necessària per a protegir el compte.\n\nDel centre es tracten nom i correu institucional, classes, configuració i professorat autoritzat.',
            ),
            _PrivacySection(
              title: '5. Per a què s’utilitzen les dades',
              content:
                  'Les dades s’utilitzen exclusivament per a gestionar el passaport lector, registrar i revisar lectures, calcular punts i progrés, participar en reptes educatius, facilitar l’acompanyament docent, generar estadístiques de classe i mantindre la seguretat i el funcionament del servici.\n\nNo s’utilitzen per a publicitat, perfilat comercial, venda de dades ni comunicacions comercials.',
            ),
            _PrivacySection(
              title: '6. Investigació i millora de l’aplicació',
              content:
                  'Les dades individuals o pseudonimitzades de l’alumnat no s’utilitzen per a investigació pròpia del desenvolupador. Per a estudis, informes o millores generals només es poden utilitzar estadístiques agregades i anonimitzades que no permeten identificar ni tornar a identificar alumnat, professorat o centres.',
            ),
            _PrivacySection(
              title: '7. Base jurídica',
              content:
                  'El centre educatiu determina la base jurídica aplicable. Quan Joc Lector s’utilitza dins de l’activitat educativa, el tractament pot estar emparat en el compliment de la funció educativa i en una missió realitzada en interés públic, segons la normativa educativa aplicable.\n\nL’ús de Joc Lector està subjecte a esta informació i a la política de protecció de dades del centre; no es presenta el consentiment com a base jurídica automàtica.',
            ),
            _PrivacySection(
              title: '8. Ressenyes i continguts públics',
              content:
                  'Les ressenyes són privades per defecte. Només poden mostrar-se públicament si han sigut revisades i validades pel professorat, estan marcades expressament com a visibles i no contenen dades que identifiquen l’alumne o altres persones. En la part pública només es mostra, si correspon, el pseudònim lector; mai noms, correus ni codis d’accés.\n\nNo s’han d’incloure noms, telèfons, correus, xarxes socials ni dades d’altres persones en una ressenya.',
            ),
            _PrivacySection(
              title: '9. On s’allotgen les dades i tercers tècnics',
              content:
                  'La plataforma utilitza un servidor web, Odoo, una base de dades, còpies de seguretat i un servici de correu per al seu funcionament. Les peticions poden generar registres tècnics del servidor, com l’adreça IP, el navegador o user-agent, la ruta consultada, la data i el resultat de la petició.\n\nLa identificació contractual de l’allotjament, correu i altres possibles subencarregats correspon a la documentació de servici facilitada al centre. Esta pantalla no afirma una ubicació o absència de transferències internacionals que no haja sigut verificada contractualment.',
            ),
            _PrivacySection(
              title: '10. Quant de temps es conserven',
              content:
                  'Les dades es conserven mentre la classe o el compte estiguen actius i durant els terminis necessaris per a prestar el servici, protegir-lo i atendre obligacions aplicables. En tancar o eliminar una classe, el centre pot sol·licitar la supressió o anonimització.\n\nEls terminis concrets de dades, còpies de seguretat i registres tècnics han de constar en la política de conservació acordada amb cada centre. No s’indica un termini automàtic que el sistema encara no puga garantir.',
            ),
            _PrivacySection(
              title: '11. Seguretat',
              content:
                  'Joc Lector aplica mesures per limitar l’accés i evitar la pèrdua, alteració o consulta no autoritzada. El trànsit web usa HTTPS; els tokens i codis d’autenticació persistents es guarden mitjançant hash o pistes parcials; i el professorat només pot accedir a centres, classes i alumnat assignats. Les accions d’assistència i validació poden quedar registrades per seguretat i auditoria.',
            ),
            _PrivacyContactSection(),
            _PrivacySection(
              title: '13. Informació per a les famílies i l’alumnat',
              content:
                  'El centre facilitarà esta informació a l’alumnat i, quan corresponga, a les famílies o representants legals, amb un llenguatge adaptat a l’edat.\n\nEn resum:\n• No demanem el teu nom.\n• No necessites correu ni compte digital.\n• Entres amb un codi i un pseudònim.\n• El professor sap quin pseudònim et correspon.\n• Joc Lector no guarda eixa correspondència.\n• Les lectures només les veu el professorat autoritzat.\n• No utilitzem les dades per a publicitat.\n• Pots demanar que revisen o corregisquen les teues dades.',
            ),
            _PrivacySection(
              title: 'Condicions d’ús',
              content:
                  'L’ús de Joc Lector està subjecte a estes condicions, a la política de protecció de dades del centre i a les instruccions internes que siguen aplicables.',
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyIntro extends StatelessWidget {
  const _PrivacyIntro();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informació essencial',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              const Text(
                'Joc Lector està dissenyat per reduir al mínim les dades personals necessàries. '
                'L’alumnat no introduïx el nom, cognoms, correu ni cap identitat digital: '
                'accedix amb un codi i un pseudònim lector.\n\n'
                'El pseudònim i l’activitat lectora associada són dades pseudonimitzades. '
                'El centre o el professor conserva separadament la correspondència amb l’alumne real. '
                'Esta correspondència no s’envia ni es guarda en Joc Lector.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Versió 2026-07-21 · En vigor des del 21/07/2026 · Última actualització: 21/07/2026',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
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
          '12. Com exercir els drets',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        children: [
          Text(
            'Les persones interessades poden exercir els drets d’accés, rectificació, supressió, limitació i oposició davant del centre educatiu, com a responsable del tractament. També poden escriure al contacte tècnic de Joc Lector perquè la sol·licitud siga traslladada al centre. Es pot presentar una reclamació davant l’Agència Espanyola de Protecció de Dades.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _obrirCorreu,
              icon: const Icon(Icons.mail_outline_rounded),
              label: const Text('Escriure al contacte tècnic'),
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
