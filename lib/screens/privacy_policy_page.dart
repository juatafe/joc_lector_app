import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/app_texts.dart';
import '../config/privacy_config.dart';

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
          children: [
            const _PrivacyIntro(),
            const _PrivacySection(
              title: '1. Qui és responsable del tractament',
              content:
                  'El centre educatiu que activa i utilitza Joc Lector és el responsable del tractament en l’àmbit de la seua activitat educativa. El centre decidix quines classes utilitzen l’aplicació, quin professorat hi té accés i durant quant de temps es conserva la informació.\n\nLes dades de contacte específiques del centre i del seu delegat o delegada de protecció de dades han de ser facilitades pel mateix centre.',
            ),
            const _PrivacySection(
              title: '2. Qui presta el servici tècnic',
              content:
                  'Joc Lector ha sigut desenvolupat de manera independent per Juan Bautista Talens Felis, sense publicitat. No és una aplicació oficial, patrocinada o avalada per la Generalitat Valenciana ni per la Universitat Politècnica de València.\n\nEl prestador tècnic actua d’acord amb les instruccions del responsable i no decidix unilateralment sobre els drets de les persones afectades. Contacte tècnic: juatafe@upv.es.',
            ),
            const _PrivacySection(
              title: '3. Com accedix l’alumnat',
              content:
                  'L’alumnat no inicia sessió amb Google, Microsoft, identitat digital ni correu institucional. Accedix mitjançant un codi de classe, un codi individual i un pseudònim lector generat per l’aplicació.\n\nJoc Lector no demana nom, cognoms, DNI, correu, telèfon, fotografia, adreça ni compte institucional. El professor o el centre conserva fora de la plataforma, separadament i de manera segura, la correspondència entre els codis i l’alumnat real.',
            ),
            const _PrivacySection(
              title: '4. Quines dades es tracten',
              content:
                  'De l’alumnat es tracten, associades al pseudònim lector: llibres i lectures, pàgines, ressenyes, evidències, estat de revisió, valoracions docents, punts, reptes, progrés i dates de registre i validació. Són dades personals pseudonimitzades, encara que no continguen identificadors directes.\n\nDel professorat es tracten nom i cognoms, correu professional, centre, rol i permisos, accions de validació i assistència docent, i informació tècnica necessària per a protegir el compte.\n\nDel centre es tracten nom i correu institucional, classes, configuració i professorat autoritzat.',
            ),
            const _PrivacySection(
              title: '5. Per a què s’utilitzen les dades',
              content:
                  'Les dades educatives s’utilitzen exclusivament per a gestionar el passaport lector, registrar i revisar lectures, calcular punts i progrés, participar en reptes educatius, facilitar l’acompanyament docent, generar estadístiques internes del centre i mantindre la seguretat i el funcionament del servici.\n\nJoc Lector pot generar recomptes globals sobre els llibres registrats com a lectures validades, però només als centres que activen expressament esta opció, desactivada per defecte. Activar-la o desactivar-la no afecta les funcions educatives. Els recomptes s’utilitzen per a millorar el catàleg, els reptes i el funcionament general. No s’utilitzen per a publicitat, perfilat comercial, venda de dades ni comunicacions comercials.',
            ),
            const _PrivacySection(
              title: '6. Investigació i millora de l’aplicació',
              content:
                  'La investigació formal està desactivada. El procés de recompte partix de dades educatives pseudonimitzades, però la informació destinada a la consulta estadística només inclou dades bibliogràfiques i recomptes agregats de períodes mensuals tancats.\n\nLes estadístiques no mostren pseudònims, codis, ressenyes, alumnat, classes, centres, professorat, adreces IP ni identificadors interns. Els recomptes inferiors al llindar mínim de 10 no es mostren. El desenvolupador no utilitza les lectures individuals, les trajectòries lectores ni les ressenyes per a estudiar l’alumnat.\n\nEstes estadístiques ordinàries no activen una investigació formal. Abans de qualsevol investigació futura caldrà aprovar el protocol, la base jurídica i les autoritzacions aplicables.',
            ),
            const _PrivacySection(
              title: '7. Base jurídica',
              content:
                  'El centre educatiu i, si correspon, l’Administració educativa han de determinar i documentar la base jurídica. Quan Joc Lector s’utilitza dins de la funció educativa, s’han de valorar el Reglament (UE) 2016/679, la Llei orgànica 3/2018 i la disposició addicional vint-i-tresena de la Llei orgànica 2/2006, que emmarca el tractament de dades necessari per a la funció docent.\n\nNo es presenta el consentiment com a base jurídica automàtica. La referència a estes normes no substituïx l’anàlisi del responsable ni del DPD.',
            ),
            const _PrivacySection(
              title: '8. Ressenyes i continguts públics',
              content:
                  'Les ressenyes són privades per defecte. Només poden mostrar-se públicament després d’una revisió i autorització expressa d’un docent de la classe. El docent ha de comprovar que el text no identifica l’alumne ni altres persones. Els avisos automàtics són preventius i no garantixen l’anonimat.\n\nEn públic només es poden mostrar el títol, autoria, portada o informació bibliogràfica, ISBN i text validat. No es mostra el pseudònim, centre, classe, professorat, codis, punts, dates precises, evidències ni identificadors interns.',
            ),
            const _PrivacySection(
              title: '9. On s’allotgen les dades i tercers tècnics',
              content:
                  'La plataforma utilitza un servidor web, Odoo, una base de dades, còpies de seguretat i un servici de correu per al seu funcionament. Les peticions poden generar registres tècnics del servidor, com l’adreça IP, el navegador o user-agent, la ruta consultada, la data i el resultat de la petició. Les cerques bibliogràfiques poden consultar Open Library sense incloure pseudònims, codis ni textos de l’alumnat.\n\nLa identificació contractual de l’allotjament, correu i altres possibles subencarregats correspon a la documentació de servici facilitada al centre. El centre ha de rebre esta informació abans d’activar el servici. Esta pantalla no afirma una ubicació o absència de transferències internacionals que no haja sigut verificada contractualment.',
            ),
            const _PrivacySection(
              title: '10. Quant de temps es conserven',
              content:
                  'Les dades es conserven mentre la classe o el compte estiguen actius i durant els terminis necessaris per a prestar el servici, protegir-lo i atendre obligacions aplicables. En tancar o eliminar una classe, el centre pot sol·licitar la supressió o anonimització. El contingut públic es pot retirar immediatament.\n\nEls terminis concrets de dades, recomptes bibliogràfics, instantànies, còpies de seguretat i registres tècnics han de constar en la política de conservació acordada amb cada centre. No s’indica un termini automàtic que el sistema encara no puga garantir. La baixa revoca primer l’accés; l’eliminació definitiva ha de respectar les dependències i les instruccions del responsable.',
            ),
            const _PrivacySection(
              title: '11. Seguretat',
              content:
                  'Joc Lector aplica mesures per limitar l’accés i evitar la pèrdua, alteració o consulta no autoritzada. El trànsit web usa HTTPS; els tokens persistents es guarden al servidor mitjançant hash; i els permisos separen centres i classes. Les accions d’assistència i validació poden quedar registrades per seguretat i auditoria.\n\nEl Reial decret 311/2022, que regula l’Esquema Nacional de Seguretat, s’ha de valorar quan resulte aplicable al sistema o a l’Administració responsable. Esta menció no afirma que el servici haja obtingut una certificació o conformitat ENS.',
            ),
            const _PrivacyContactSection(),
            const _PrivacySection(
              title: '13. Informació per a les famílies i l’alumnat',
              content:
                  'El centre facilitarà esta informació a l’alumnat i, quan corresponga, a les famílies o representants legals, amb un llenguatge adaptat a l’edat.\n\nEn resum:\n• No demanem el teu nom.\n• No necessites correu ni compte digital.\n• Entres amb un codi i un pseudònim.\n• El professor sap quin pseudònim et correspon.\n• Joc Lector no guarda eixa correspondència.\n• Les lectures només les veu el professorat autoritzat.\n• No utilitzem les dades per a publicitat.\n• Pots demanar que revisen o corregisquen les teues dades.',
            ),
            const _PrivacySection(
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
                'El centre o el docent conserva separadament la correspondència amb l’alumne real. '
                'Esta correspondència no s’envia ni es guarda en Joc Lector.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Versió: ${PrivacyConfig.privacyPolicyVersion} · Data d’efectes: ${PrivacyConfig.privacyPolicyEffectiveDate}',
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
      path: PrivacyConfig.technicalContact,
      queryParameters: const {'subject': PrivacyConfig.contactSubject},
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
            'Les persones interessades poden exercir els drets d’accés, rectificació, supressió, limitació i oposició sobre les dades educatives pseudonimitzades davant del centre educatiu, com a responsable del tractament. També poden escriure al contacte tècnic perquè la sol·licitud siga traslladada al centre.\n\nMentre existix la lectura educativa, esta conserva un marcador tècnic que permet evitar duplicats i corregir el recompte si s’anul·la. La instantània estadística consultable no conté eixe marcador ni permet extraure individualment una contribució. Es pot presentar una reclamació davant l’Agència Espanyola de Protecció de Dades.',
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
