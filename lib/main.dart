import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/alumne_passaport_entry_page.dart';
import 'screens/professor_public_action_page.dart';
import 'screens/selector_rol_page.dart';
import 'widgets/accessibility_scale_control.dart';

void main() {
  runApp(const JocLectorApp());
}

class JocLectorApp extends StatefulWidget {
  const JocLectorApp({super.key});

  @override
  State<JocLectorApp> createState() => _JocLectorAppState();
}

class _JocLectorAppState extends State<JocLectorApp> {
  static const _textScaleKey = 'accessibility_text_scale';
  double _textScale = 1;

  @override
  void initState() {
    super.initState();
    _loadTextScale();
  }

  Future<void> _loadTextScale() async {
    final preferences = await SharedPreferences.getInstance();
    final savedScale = preferences.getDouble(_textScaleKey);
    if (!mounted || savedScale == null) return;
    setState(() => _textScale = AccessibilityScale.normalise(savedScale));
  }

  Future<void> _setTextScale(double scale) async {
    final normalised = AccessibilityScale.normalise(scale);
    setState(() => _textScale = normalised);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_textScaleKey, normalised);
  }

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
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final systemScale = mediaQuery.textScaler.scale(1);
        final mobileBaseScale = mediaQuery.size.width < 600 ? 1.15 : 1.0;
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(
              systemScale * mobileBaseScale * _textScale,
            ),
          ),
          child: Stack(
            children: [
              if (child != null) child,
              Positioned(
                left: 12,
                bottom: 12,
                child: SafeArea(
                  child: AccessibilityScaleControl(
                    value: _textScale,
                    onChanged: _setTextScale,
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
