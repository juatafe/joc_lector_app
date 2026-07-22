import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joc_lector/main.dart';
import 'package:joc_lector/i18n/app_texts.dart';
import 'package:joc_lector/models/llibre.dart';
import 'package:joc_lector/models/classe_lectora.dart';
import 'package:joc_lector/models/llibre_cataleg.dart';
import 'package:joc_lector/models/resultat_llibre_public.dart';
import 'package:joc_lector/models/repte_lector.dart';
import 'package:joc_lector/models/odoo_sync.dart';
import 'package:joc_lector/models/delegated_student_session.dart';
import 'package:joc_lector/models/effective_student_session.dart';
import 'package:joc_lector/presentation/bingo_condition_presenter.dart';
import 'package:joc_lector/services/cataleg_llibres_service.dart';
import 'package:joc_lector/services/odoo_sync_service.dart';
import 'package:joc_lector/services/teacher_classes_repository.dart';
import 'package:joc_lector/services/challenge_scoring_rules.dart';

void main() {
  test('Les regles de puntuació dels reptes són centrals i no editables', () {
    final collection = ChallengeScoringRules.preview(
      type: TipusRepte.colleccio,
      requiredItems: 3,
    );
    final bingo = ChallengeScoringRules.preview(type: TipusRepte.bingo);
    expect(collection.maximumPoints, 6);
    expect(collection.completionBonus, 3);
    final collectionExample = ChallengeScoringRules.preview(
      type: TipusRepte.colleccio,
      requiredItems: 8,
    );
    expect(collectionExample.maximumPoints, 16);
    expect(
      collectionExample.maximumPoints + 8 * ChallengeScoringRules.readingPoints,
      32,
    );
    expect(bingo.lines, contains('18 punts per completar una línia'));
    expect(bingo.maximumPoints, 126);

    final screen = File(
      'lib/screens/professor_reptes_page.dart',
    ).readAsStringSync();
    final api = File('lib/services/odoo_api_service.dart').readAsStringSync();
    expect(screen, isNot(contains('Punts històrics del repte')));
    expect(screen, isNot(contains('_puntsController')));
    expect(api, isNot(contains("'punts': repte.punts")));
  });

  test('El servidor substituïx classes institucionals antigues', () {
    const antiga = ClasseLectora(
      nom: 'Club lector de prova',
      curs: '5é',
      codi: 'ANTIGA',
      dataCreacio: '',
      serverId: '1',
    );
    const actual = ClasseLectora(
      nom: 'La que voldria',
      curs: '6é',
      codi: 'ACTUAL',
      dataCreacio: '',
      serverId: '2',
      alumneCount: 26,
    );
    final result = TeacherClassesRepository.reconcile(
      cached: const [antiga],
      remote: const [actual],
    );
    expect(result, hasLength(1));
    expect(result.single.serverId, '2');
    expect(result.single.totalAlumnes, 26);
  });

  test('Una resposta buida elimina la memòria cau confirmada', () {
    const antiga = ClasseLectora(
      nom: 'Club lector',
      curs: '4t',
      codi: 'LOCAL',
      dataCreacio: '',
      serverId: '9',
    );
    expect(
      TeacherClassesRepository.reconcile(
        cached: const [antiga],
        remote: const [],
      ),
      isEmpty,
    );
  });

  test('No conserva ni tan sols esborranys locals de classes docents', () {
    const draft = ClasseLectora(
      nom: 'Pendent',
      curs: '3r',
      codi: 'PENDING',
      dataCreacio: '',
      clientUid: 'client-1',
      syncState: 'pending',
    );
    const remote = ClasseLectora(
      nom: 'Pendent sincronitzada',
      curs: '3r',
      codi: 'REMOTE',
      dataCreacio: '',
      serverId: '22',
      clientUid: 'client-1',
    );
    expect(
      TeacherClassesRepository.reconcile(
        cached: const [draft],
        remote: const [],
      ),
      isEmpty,
    );
    final synced = TeacherClassesRepository.reconcile(
      cached: const [draft],
      remote: const [remote, remote],
    );
    expect(synced, hasLength(1));
    expect(synced.single.serverId, '22');
  });

  test('Classes lectores actualitza en entrar i permet pull to refresh', () {
    final source = File(
      'lib/screens/professor_classes_page.dart',
    ).readAsStringSync();
    expect(source, contains('_repository.syncTeacherClasses()'));
    expect(source, contains('RefreshIndicator('));
    expect(source, contains('Actualitzant classes…'));
    expect(source, contains('Tornar-ho a provar'));
    expect(source, isNot(contains('_fusionarClasses(')));
  });

  test('La sessió delegada aporta el context institucional complet', () {
    final delegated = DelegatedStudentSession.fromJson({
      'delegated_token': 'delegated-token',
      'mode': 'student_assistance',
      'date_expires': '2026-07-21T18:00:00',
      'permissions': ['student_read', 'student_submit'],
      'student': {
        'id': 7,
        'name': 'id01-rabosa',
        'enrollment_id': 11,
        'enrollment_state': 'active',
        'class_id': 3,
        'class_name': 'La que voldria',
        'centre_id': 2,
        'passport_id': 13,
        'reader_code': 'RABOSA01',
      },
    });
    final effective = EffectiveStudentSession.delegated(delegated);

    expect(effective.origin, StudentSessionOrigin.teacherAssistance);
    expect(effective.hasEffectiveStudentAccess, isTrue);
    expect(effective.institutional, isTrue);
    expect(effective.enrollmentId, '11');
    expect(effective.classId, '3');
    expect(effective.centreId, '2');
    expect(effective.passportId, '13');
    expect(effective.readerCode, 'RABOSA01');
  });

  test('La posició usa el context efectiu i no oferix vinculació', () {
    final source = File(
      'lib/screens/ranking_alumne_page.dart',
    ).readAsStringSync();
    expect(source, contains('EffectiveStudentSession.resolve'));
    expect(source, isNot(contains('EntrarCodiPage')));
    expect(source, isNot(contains('connectarAmbCodiCentre')));
  });

  test('El detall centralitza els codis i acaba en Progrés lector', () {
    final home = File(
      'lib/screens/professor_classe_detall_page.dart',
    ).readAsStringSync();
    final codes = File(
      'lib/screens/professor_alumnes_page.dart',
    ).readAsStringSync();
    final progress = File(
      'lib/screens/professor_progres_page.dart',
    ).readAsStringSync();
    expect(home, isNot(contains("Llistat d'alumnat")));
    expect(home, contains('AppTexts.classeCodisAlumnat'));
    expect(home, contains("total == 1 ? '1 codi individual'"));
    expect(codes, contains('AppTexts.llistatCodisAlumnat'));
    expect(codes, contains('Copiar codi individual'));
    expect(codes, contains("alumne.actiu ? 'Actiu'"));
    expect(progress, contains("label: const Text('Vore espai lector')"));
    expect(progress, contains('TeacherStudentSpacePage(session: session)'));
  });

  test(
    'Les caselles de bingo mostren condicions naturals i estat del servidor',
    () {
      final cell = BingoCasellaRepte.fromJson({
        'id': 7,
        'name': 'Casella 7',
        'order': 7,
        'row': 3,
        'column': 1,
        'condition_type': 'language',
        'condition_value': 'val',
        'status': 'in_review',
        'status_reason': 'Hi ha una lectura compatible pendent de revisió.',
        'compatible_readings': [
          {
            'id': 12,
            'title': 'Tirant lo Blanc',
            'validation_status': 'pendent',
          },
        ],
      });

      expect(BingoConditionPresenter.text(cell), 'Llig un llibre en valencià.');
      expect(cell.ordre, 7);
      expect(cell.fila, 3);
      expect(cell.columna, 1);
      expect(cell.estat, 'in_review');
      expect(cell.lecturesCompatibles.single['id'], 12);
    },
  );

  test(
    'La posició del bingo usa coordenades del servidor i graella lògica',
    () {
      final repte = RepteLector.fromJson({
        'id': 1,
        'name': 'Cartó',
        'tipus': 'bingo',
        'grid_columns': 3,
        'bingo_caselles': List.generate(
          9,
          (index) => {
            'id': index + 1,
            'order': index + 1,
            'name': 'Casella ${index + 1}',
            if (index == 4) 'row': 9,
            if (index == 4) 'column': 8,
          },
        ),
      });

      expect(repte.bingoPosicio(0).titol, 'Fila 1 · Columna 1');
      expect(repte.bingoPosicio(3).etiqueta, 'F2 · C1');
      expect(repte.bingoPosicio(8).resum, 'Casella 9 de 9');
      expect(repte.bingoPosicio(4).titol, 'Fila 9 · Columna 8');
    },
  );

  test('La classificació interpreta separadors i alumne actual', () {
    final ranking = OdooRankingMeu.fromJson({
      'ranking_visible': true,
      'summary': {
        'total_points': 120,
        'position': 2,
        'participants': 26,
        'points_to_next_position': 10,
        'validated_books': 5,
        'validated_pages': 620,
        'reading_points': 50,
        'challenge_points': 70,
      },
      'ranking': [
        {'position': 1, 'reader_alias': '045-teuladi', 'total_points': 130},
        {'separator': true},
        {
          'position': 2,
          'reader_alias': '138-rabosa',
          'total_points': 120,
          'is_current': true,
        },
      ],
    });

    expect(ranking.rankingVisible, isTrue);
    expect(ranking.posicioClasse, 2);
    expect(ranking.pointsToNextPosition, 10);
    expect(ranking.readingPoints, 50);
    expect(ranking.entries[1].separator, isTrue);
    expect(ranking.entries.last.isCurrent, isTrue);
    expect(ranking.entries.last.readerAlias, '138-rabosa');
  });

  test('El bingo és consultable i no permet completar caselles manualment', () {
    final source = File(
      'lib/screens/alumne_reptes_page.dart',
    ).readAsStringSync();
    expect(source, contains('child: InkWell('));
    expect(source, contains('onTap: () => _obrirCasella(repte, casella)'));
    expect(source, contains('Registrar una lectura per a esta casella'));
    expect(source, contains('Triar entre les meues lectures'));
    expect(source, contains('Navigator.of(dialogContext).pop()'));
    expect(source, contains('vincularLecturaCasella'));
    expect(source, isNot(contains('marcarCompletada')));
  });

  test('El presentador cobreix les condicions sense valors interns', () {
    BingoCasellaRepte cell(String type, [String value = '']) =>
        BingoCasellaRepte(
          id: type,
          titol: 'Casella 1',
          tipusCondicio: type,
          valorCondicio: value,
        );
    expect(
      BingoConditionPresenter.text(cell('poetry')),
      'Llig un llibre de poesia.',
    );
    expect(
      BingoConditionPresenter.text(cell('min_pages', '105')),
      contains('105 pàgines'),
    );
    expect(
      BingoConditionPresenter.text(cell('recommendation', 'teacher')),
      isNot(contains('teacher')),
    );
    expect(
      BingoConditionPresenter.text(cell('free', 'Llig davall d’un arbre.')),
      'Llig davall d’un arbre.',
    );
  });

  test('Llibre migra camps nous del passaport lector', () {
    final llibre = Llibre.fromJson({
      'titol': 'Wonder',
      'autor': 'R. J. Palacio',
      'pagines': 416,
      'estat': LlibreEstat.llegit,
      'dataLectura': '2026-06-12',
      'visiblePublicament': true,
    });

    expect(llibre.dataFi, '2026-06-12');
    expect(llibre.visiblePublicament, isTrue);
    expect(llibre.toJson()['dataFi'], '2026-06-12');
    expect(llibre.toJson()['visiblePublicament'], isTrue);
  });

  test('Llibre conserva camps de sincronitzacio Odoo', () {
    final llibre = Llibre.fromJson({
      'titol': 'Invisible',
      'autor': 'Eloy Moreno',
      'pagines': 304,
      'client_uid': 'local-1',
      'server_id': 42,
      'sync_status': LlibreSyncStatus.sincronitzat,
      'last_sync_at': '2026-07-02T10:00:00',
      'sync_error': '',
      'estat_validacio': LlibreValidacio.validat,
      'visible_publicament': true,
    });

    expect(llibre.clientUid, 'local-1');
    expect(llibre.serverId, '42');
    expect(llibre.syncStatus, LlibreSyncStatus.sincronitzat);
    expect(llibre.lastSyncAt, '2026-07-02T10:00:00');
    expect(llibre.validacio, LlibreValidacio.validat);
    expect(llibre.visiblePublicament, isTrue);
    expect(llibre.toJson()['clientUid'], 'local-1');
    expect(llibre.toJson()['estatValidacio'], LlibreValidacio.validat);
  });

  test('Llibre llig estat_app i estatValidacio camelCase', () {
    final llibre = Llibre.fromJson({
      'titol': 'La plaça del Diamant',
      'autor': 'Mercè Rodoreda',
      'pagines': 240,
      'clientUid': 'camel-1',
      'serverId': '99',
      'estat': 'finished',
      'estat_app': 'acabat',
      'estatValidacio': LlibreValidacio.pendent,
      'dataInici': '2026-07-01',
      'dataFi': '2026-07-02',
      'visiblePublicament': true,
    });

    expect(llibre.estat, LlibreEstat.llegit);
    expect(LlibreEstat.label(llibre.estat), 'Acabat');
    expect(llibre.validacio, LlibreValidacio.pendent);
    expect(llibre.clientUid, 'camel-1');
    expect(llibre.serverId, '99');
  });

  test('La fusio Odoo no duplica amb el mateix clientUid', () {
    const local = Llibre(
      titol: 'Test',
      autor: 'Autoria',
      pagines: 100,
      clientUid: 'mateix-client',
      syncStatus: LlibreSyncStatus.pendent,
    );

    const servidor = Llibre(
      titol: 'Test',
      autor: 'Autoria',
      pagines: 100,
      clientUid: 'mateix-client',
      serverId: '501',
      validacio: LlibreValidacio.pendent,
    );

    final fusionats = OdooSyncService.fusionarLecturesSincronitzades(
      locals: [local],
      servidor: [servidor],
    );

    expect(fusionats, hasLength(1));
    expect(fusionats.single.serverId, '501');
    expect(fusionats.single.validacio, LlibreValidacio.pendent);
    expect(fusionats.single.syncStatus, LlibreSyncStatus.sincronitzat);
  });

  test('El cataleg remot buit elimina la copia local antiga', () async {
    SharedPreferences.setMockInitialValues({});
    const llibreAntic = LlibreCataleg(
      id: '42',
      titol: 'Llibre eliminat en Odoo',
      autor: 'Autoria',
      pagines: 100,
    );
    await CatalegLlibresService.guardarCataleg([llibreAntic]);

    final sincronitzats = await CatalegLlibresService.sincronitzarCatalegOdoo(
      carregarRemots: () async => const [],
    );

    expect(sincronitzats, isEmpty);
    expect(await CatalegLlibresService.carregarCataleg(), isEmpty);
  });

  test('Resultat públic limita editorials i normalitza autor', () {
    final resultat = ResultatLlibrePublic.fromJson({
      'title': 'El petit príncep',
      'authors': ['Saint-Exupéry, Antoine de ('],
      'publisher': List.generate(
        200,
        (index) => 'Editorial pública número $index',
      ).join(', '),
      'isbn': ['1234567890', '9788434210622'],
      'language': ['cat', 'spa'],
      'source': 'openlibrary_search',
    });

    expect(resultat.millorEdicio.editorial, 'Editorial pública número 0');
    expect(resultat.millorEdicio.autor, 'Antoine de Saint-Exupéry');
    expect(resultat.millorEdicio.isbn, '9788434210622');
    expect(resultat.millorEdicio.idioma, 'ca');
  });

  test(
    'Resultat públic conserva edicions agrupades i la catalana suggerida',
    () {
      final resultat = ResultatLlibrePublic.fromJson({
        'title': 'El petit príncep',
        'match_type': 'exact',
        'editions': [
          {
            'title': 'Le petit prince',
            'authors': ['Antoine de Saint-Exupéry'],
            'language': 'fr',
            'isbn13': '9782070612758',
          },
          {
            'title': 'El petit príncep',
            'authors': ['Antoine de Saint-Exupéry'],
            'language': 'ca',
            'publisher': 'Parramón',
            'isbn13': '9788434210622',
          },
        ],
        'language': 'ca',
        'publisher': 'Parramón',
        'isbn13': '9788434210622',
      });

      expect(resultat.coincidenciaPrincipal, isTrue);
      expect(resultat.totalEdicions, 2);
      expect(resultat.millorEdicio.idioma, 'ca');
    },
  );

  test('Les llengües es mostren amb etiquetes diferenciades', () {
    expect(ResultatLlibrePublic.etiquetaIdioma('val'), 'Valencià');
    expect(ResultatLlibrePublic.etiquetaIdioma('ca'), 'Català');
    expect(ResultatLlibrePublic.etiquetaIdioma('es'), 'Castellà');
    expect(ResultatLlibrePublic.etiquetaIdioma('fr'), 'Francés');
  });

  test('Repte antic manté compatibilitat i data falsa queda buida', () {
    final repte = RepteLector.fromJson({
      'id': 7,
      'name': 'Repte antic',
      'active': true,
      'data_fi': false,
    });

    expect(repte.status, EstatRepte.publicat);
    expect(repte.dataFi, isEmpty);
  });

  test('Repte llig els nous estats explícits', () {
    final repte = RepteLector.fromJson({
      'id': 8,
      'name': 'Repte ocult',
      'status': 'hidden',
      'participation_count': 3,
    });

    expect(repte.status, EstatRepte.ocult);
    expect(EstatRepte.label(repte.status), 'Ocult');
    expect(repte.participationCount, 3);
  });

  test('Bingo conserva mida, tipus de casella i premis independents', () {
    final repte = RepteLector.fromJson({
      'id': 9,
      'name': 'Bingo 4x4',
      'tipus': 'bingo',
      'bingo_rows': 4,
      'bingo_columns': 4,
      'bingo_line_enabled': true,
      'bingo_line_points': 30,
      'bingo_full_enabled': true,
      'bingo_full_points': 120,
      'bingo_caselles': [
        {
          'id': 1,
          'name': 'En valencià',
          'condition_type': 'language',
          'condition_value': 'val',
          'required': true,
        },
      ],
    });

    expect(repte.bingoRows * repte.bingoColumns, 16);
    expect(repte.bingoLineEnabled, isTrue);
    expect(repte.bingoFullEnabled, isTrue);
    expect(repte.bingoLinePoints, 30);
    expect(repte.bingoFullPoints, 120);
    expect(repte.bingoCaselles.single.tipusCondicio, 'language');
    expect(repte.toJson()['bingo_columns'], 4);
  });

  test('Una condició no bibliogràfica no envia llibres ocults', () {
    const llibre = LlibreRepte(id: '42', titol: 'Llibre temporal');
    const poesia = BingoCasellaRepte(
      id: '1',
      titol: 'Poesia',
      tipusCondicio: 'poetry',
      llibres: [llibre],
    );
    const concret = BingoCasellaRepte(
      id: '2',
      titol: 'Llibre',
      tipusCondicio: 'book',
      llibres: [llibre],
    );

    expect(poesia.toJson()['llibre_ids'], isEmpty);
    expect(concret.toJson()['llibre_ids'], ['42']);
  });

  test('Els premis nous són per defecte per a totes les persones', () {
    const repte = RepteLector(
      id: '1',
      titol: 'Bingo',
      descripcio: '',
      tipus: TipusRepte.bingo,
      objectiu: 9,
      codiClasse: 'A',
    );
    expect(repte.bingoLineAwardMode, 'all');
    expect(repte.bingoFullAwardMode, 'all');
  });

  test('Llibre concret i condició lliure bloquegen si estan incomplets', () {
    const senseLlibre = BingoCasellaRepte(
      id: '1',
      titol: 'Llibre',
      tipusCondicio: 'book',
    );
    const lliureBuida = BingoCasellaRepte(
      id: '2',
      titol: 'Lliure',
      tipusCondicio: 'free',
    );
    const lliureCompleta = BingoCasellaRepte(
      id: '3',
      titol: 'Lliure',
      tipusCondicio: 'free',
      valorCondicio: 'Llig un llibre ambientat en un altre país.',
    );
    expect(senseLlibre.configurada, isFalse);
    expect(lliureBuida.configurada, isFalse);
    expect(lliureCompleta.configurada, isTrue);
  });

  test('Els textos visibles no mostren terminologia tècnica ni cobrar', () {
    final visibleFiles = [
      'lib/i18n/app_texts.dart',
      'lib/screens/professor_reptes_page.dart',
      'lib/screens/privacy_policy_page.dart',
      'lib/screens/professor_validacions_page.dart',
      'lib/screens/estat_connexio_page.dart',
    ];
    final visibleText = visibleFiles
        .map((path) => File(path).readAsStringSync())
        .join('\n');

    expect(
      RegExp(
        r'Calculad[ao] per Odoo|tarifa Odoo|Odoo comptarà|Error d.Odoo|contra un backend',
        caseSensitive: false,
      ).hasMatch(visibleText),
      isFalse,
    );
    expect(
      RegExp(
        r'\bcobr(ar|a|at|ada|ats|ades)\b',
        caseSensitive: false,
      ).hasMatch(visibleText),
      isFalse,
    );
    expect(AppTexts.recompensaClasse, contains('persona guanyadora'));
    expect(AppTexts.recompensaCentre, contains('tot el centre'));
    expect(AppTexts.recompensaComunitat, contains('comunitat Joc Lector'));
  });

  test('La vista del repte usa una única acció PDF amb textos visibles', () {
    final source = File(
      'lib/screens/professor_reptes_page.dart',
    ).readAsStringSync();

    expect(source, contains("label: const Text('Vore PDF')"));
    expect(source, isNot(contains("label: const Text('Imprimir')")));
    expect(source, isNot(contains("label: const Text('Descarregar PDF')")));
    expect(
      source,
      contains('Llig un llibre recomanat per un professor o professora.'),
    );
    expect(source, contains("'val': 'valencià'"));
    expect(source, contains(r'Llig un llibre en $language.'));
    expect(source, contains("label: const Text('Enviar per correu')"));
  });

  test('L’alumnat conserva els identificadors segurs del servidor', () {
    final alumne = AlumneClasse.fromJson({
      'server_id': 42,
      'matricula_id': 73,
      'ordre': 1,
      'idLlista': 'id01',
      'animal': 'Koala Verd',
      'codi_alumne': 'CODI1234',
      'active': true,
    });

    expect(alumne.serverId, '42');
    expect(alumne.matriculaId, '73');
    expect(alumne.idLlista, 'id01');
  });

  test('La interfície separa espai lector, credencial i regeneració', () {
    final listSource = File(
      'lib/screens/professor_alumnes_page.dart',
    ).readAsStringSync();
    final spaceSource = File(
      'lib/screens/teacher_student_space_page.dart',
    ).readAsStringSync();

    expect(listSource, contains('Vore espai lector'));
    expect(listSource, contains('Vore o imprimir credencial'));
    expect(listSource, contains('Regenerar codi d’accés'));
    expect(spaceSource, contains('PassaportPage'));
    expect(spaceSource, contains('Assistència docent activa'));
    expect(spaceSource, contains('Eixir de l’espai lector'));
    expect(spaceSource, contains('Els canvis quedaran '));
    expect(spaceSource, contains('registrats amb la teua identitat docent.'));
    expect(spaceSource, isNot(contains('concedir punts')));
  });

  testWidgets('L\'app mostra el selector de rols', (WidgetTester tester) async {
    await tester.pumpWidget(const JocLectorApp());

    expect(find.text('Joc Lector'), findsOneWidget);
    expect(find.text('Tria el teu rol i comença l\'aventura.'), findsOneWidget);
    expect(find.text('Entrar al meu passaport lector'), findsOneWidget);
    expect(find.text('Gestionar lectures de la classe'), findsOneWidget);
    expect(find.text('Administrar centre'), findsOneWidget);
  });

  testWidgets('la mida base del text augmenta automàticament en mòbil', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JocLectorApp());
    await tester.pump();

    final context = tester.element(find.text('Joc Lector'));
    expect(MediaQuery.textScalerOf(context).scale(1), 1.15);
  });
}
