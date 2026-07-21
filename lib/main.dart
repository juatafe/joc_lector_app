import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/alumne_passaport_entry_page.dart';
import 'screens/professor_public_action_page.dart';
import 'screens/selector_rol_page.dart';

void main() {
  runApp(const JocLectorApp());
}

class JocLectorApp extends StatelessWidget {
  const JocLectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Joc Lector',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ca', 'ES'),
      supportedLocales: const [Locale('ca', 'ES'), Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2F7D4F),
        dialogTheme: const DialogThemeData(
          insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        ),
      ),
      home: _initialHome(Uri.base),
    );
  }

  Widget _initialHome(Uri uri) {
    final path = uri.path.toLowerCase();
    final view = uri.queryParameters['view'] ?? uri.queryParameters['vista'];
    final token = uri.queryParameters['token'] ?? '';
    final action =
        uri.queryParameters['action'] ?? uri.queryParameters['accio'];

    if (view == 'professor_invitacio' || view == 'professor_invitation') {
      return ProfessorPublicActionPage(
        kind: ProfessorPublicActionKind.invitacio,
        token: token,
      );
    }

    if (view == 'professor_solicitud') {
      return ProfessorPublicActionPage(
        kind: action == 'rebutjar'
            ? ProfessorPublicActionKind.rebutjarSolicitud
            : ProfessorPublicActionKind.acceptarSolicitud,
        token: token,
      );
    }

    if (view == 'professor_acceptar_solicitud') {
      return ProfessorPublicActionPage(
        kind: ProfessorPublicActionKind.acceptarSolicitud,
        token: token,
      );
    }

    if (view == 'professor_rebutjar_solicitud') {
      return ProfessorPublicActionPage(
        kind: ProfessorPublicActionKind.rebutjarSolicitud,
        token: token,
      );
    }

    if (path == '/lectures' ||
        path == '/passaport' ||
        view == 'lectures' ||
        view == 'passaport' ||
        view == 'p') {
      return AlumnePassaportEntryPage(
        codiClasseInicial: _firstQueryValue(uri, const [
          'codi_classe',
          'codiClasse',
          'class_code',
          'classe',
        ]),
        codiAlumneInicial: _firstQueryValue(uri, const [
          'codi_alumne',
          'codiAlumne',
          'student_code',
          'codi',
        ]),
        nomVisibleInicial: _firstQueryValue(uri, const [
          'usuari',
          'nom',
          'nom_visible',
          'alias',
          'alies',
        ]),
      );
    }

    return const SelectorRolPage();
  }

  String _firstQueryValue(Uri uri, List<String> keys) {
    for (final key in keys) {
      final value = uri.queryParameters[key]?.trim();

      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    return '';
  }
}
