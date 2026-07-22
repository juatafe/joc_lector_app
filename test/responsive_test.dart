import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joc_lector/models/classe_lectora.dart';
import 'package:joc_lector/models/delegated_student_session.dart';
import 'package:joc_lector/screens/afegir_llibre_page.dart';
import 'package:joc_lector/screens/alumne_reptes_page.dart';
import 'package:joc_lector/screens/passaport_page.dart';
import 'package:joc_lector/screens/professor_classe_detall_page.dart';
import 'package:joc_lector/screens/professor_classes_page.dart';
import 'package:joc_lector/screens/teacher_student_space_page.dart';
import 'package:joc_lector/widgets/responsive_layout.dart';

const _viewports = <Size>[
  Size(320, 568),
  Size(360, 800),
  Size(390, 844),
  Size(412, 915),
  Size(600, 960),
  Size(768, 1024),
  Size(1024, 768),
  Size(1280, 720),
  Size(1366, 768),
  Size(1440, 900),
  Size(1920, 1080),
];

Future<void> _pumpAt(
  WidgetTester tester,
  Widget child,
  Size size, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child,
      ),
    ),
  );
  await tester.pump();
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason:
        '${child.runtimeType} a ${size.width}x${size.height} escala $textScale',
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('el web conserva el zoom accessible després d’arrancar Flutter', () {
    final index = File('web/index.html').readAsStringSync();
    final bootstrap = File('web/flutter_bootstrap.js').readAsStringSync();
    expect(
      index,
      contains(
        'content="width=device-width, initial-scale=1.0, viewport-fit=cover"',
      ),
    );
    expect(index, isNot(contains('user-scalable=no')));
    expect(index, contains('touch-action: pinch-zoom !important'));
    expect(
      bootstrap,
      contains("hostElement: document.querySelector('#flutter-host')"),
    );
  });

  testWidgets('breakpoints i contenidor funcionen en totes les resolucions', (
    tester,
  ) async {
    for (final size in _viewports) {
      await _pumpAt(
        tester,
        const Scaffold(
          body: AppContentContainer(
            child: ResponsiveButtons(
              children: [
                FilledButton(onPressed: null, child: Text('Acció principal')),
                OutlinedButton(
                  onPressed: null,
                  child: Text('Acció secundària'),
                ),
              ],
            ),
          ),
        ),
        size,
        textScale: size.width <= 390 ? 1.5 : 1.25,
      );
    }
  });

  testWidgets('rutes representatives no fan overflow en mòbil i escriptori', (
    tester,
  ) async {
    const classe = ClasseLectora(
      nom: 'Classe amb un nom prou llarg per provar la responsivitat',
      curs: '6é A',
      codi: 'ABC123',
      dataCreacio: '',
      serverId: '1',
      alumneCount: 2,
    );
    final screens = <Widget>[
      const ProfessorClassesPage(),
      const ProfessorClasseDetallPage(classe: classe),
      const PassaportPage(codiClasse: 'ABC123'),
      const AfegirLlibrePage(),
      const AlumneReptesPage(codiClasse: 'ABC123', llibres: []),
    ];
    for (final size in _viewports) {
      for (final screen in screens) {
        await _pumpAt(
          tester,
          screen,
          size,
          textScale: size.width < 600 ? 1.5 : 1.25,
        );
      }
    }
  });

  test('el diàleg compatible usa límits responsive i context propi', () {
    final source = File(
      'lib/screens/alumne_reptes_page.dart',
    ).readAsStringSync();
    expect(source, contains('ResponsiveDialogBody('));
    expect(source, contains('Navigator.of(dialogContext).pop()'));
    expect(source, isNot(contains('width: 420')));
  });

  testWidgets('el banner d’assistència apila l’acció en mòbil', (tester) async {
    const session = DelegatedStudentSession(
      token: 'delegated-test',
      studentId: '7',
      studentName: 'id01-rabosa amb un identificador extens',
      className: 'Classe responsive',
      expiresAt: '2099-01-01T00:00:00',
      mode: 'student_assistance',
    );
    await _pumpAt(
      tester,
      TeacherAssistanceBanner(session: session, closing: false, onExit: () {}),
      const Size(320, 568),
      textScale: 1.5,
    );
    expect(find.text('Assistència docent activa'), findsOneWidget);
    expect(find.text('Eixir de l’espai lector'), findsOneWidget);
  });

  test('totes les pantalles usen la capa responsive compartida', () {
    final exceptions = {
      'selector_rol_page.dart',
      'teacher_student_space_page.dart',
    };
    for (final file in Directory('lib/screens').listSync().whereType<File>()) {
      if (!file.path.endsWith('.dart') || exceptions.any(file.path.endsWith)) {
        continue;
      }
      final source = file.readAsStringSync();
      expect(
        source.contains('return Scaffold('),
        isFalse,
        reason: '${file.path} encara crea un Scaffold sense límit responsive',
      );
    }
  });
}
