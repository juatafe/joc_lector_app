import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:joc_lector/config/privacy_config.dart';
import 'package:joc_lector/services/privacy_local_data_service.dart';
import 'package:joc_lector/services/review_privacy_service.dart';

void main() {
  test('la investigació està desactivada per defecte', () {
    expect(PrivacyConfig.researchApproved, isFalse);
    expect(PrivacyConfig.researchEnabled, isFalse);
    expect(PrivacyConfig.anonymousBookStatisticsEnabled, isTrue);
  });

  test('el detector preventiu identifica contingut sensible', () {
    expect(
      ReviewPrivacyService.detect('Escriu a alumne@example.org'),
      isNotEmpty,
    );
    expect(
      ReviewPrivacyService.detect('Visita https://example.org'),
      isNotEmpty,
    );
    expect(ReviewPrivacyService.detect('El meu codi és ABC12345'), isNotEmpty);
    expect(
      ReviewPrivacyService.detect(
        'M’ha agradat el final perquè és sorprenent.',
      ),
      isEmpty,
    );
  });

  test('el logout elimina token i caches locals de l’alumnat', () async {
    SharedPreferences.setMockInitialValues({
      'joc_lector_passaport_personal': '[]',
      'joc_lector_llibres_ABC123': '[]',
      'joc_lector_notificacions': '[]',
      'joc_lector_classes_professor': 'teacher-data',
    });

    await PrivacyLocalDataService.clearStudentSessionData();
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('joc_lector_passaport_personal'), isFalse);
    expect(preferences.containsKey('joc_lector_llibres_ABC123'), isFalse);
    expect(preferences.containsKey('joc_lector_notificacions'), isFalse);
    expect(
      preferences.getString('joc_lector_classes_professor'),
      'teacher-data',
    );
  });

  test('la política no afirma que el pseudònim es publique', () {
    final source = File(
      'lib/screens/privacy_policy_page.dart',
    ).readAsStringSync();
    expect(source, contains('No es mostra el pseudònim'));
    expect(source, contains('La investigació formal està desactivada'));
    expect(source, contains('llindar mínim de 10'));
    expect(source, contains('períodes mensuals tancats'));
    expect(source, isNot(contains('es mostra, si correspon, el pseudònim')));
  });
}
