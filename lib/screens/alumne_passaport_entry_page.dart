import 'package:flutter/material.dart';

import '../services/alumne_context_service.dart';
import '../services/odoo_backend_config_service.dart';
import 'entrar_codi_page.dart';
import 'passaport_page.dart';

class AlumnePassaportEntryPage extends StatefulWidget {
  const AlumnePassaportEntryPage({
    super.key,
    this.codiClasseInicial = '',
    this.codiAlumneInicial = '',
    this.nomVisibleInicial = '',
  });

  final String codiClasseInicial;
  final String codiAlumneInicial;
  final String nomVisibleInicial;

  @override
  State<AlumnePassaportEntryPage> createState() =>
      _AlumnePassaportEntryPageState();
}

class _AlumnePassaportEntryPageState extends State<AlumnePassaportEntryPage> {
  late final Future<Widget> _destinacio = _carregarDestinacio();

  Future<Widget> _carregarDestinacio() async {
    if (widget.codiClasseInicial.trim().isNotEmpty ||
        widget.codiAlumneInicial.trim().isNotEmpty) {
      return EntrarCodiPage(
        codiClasseInicial: widget.codiClasseInicial,
        codiAlumneInicial: widget.codiAlumneInicial,
        nomVisibleInicial: widget.nomVisibleInicial,
        entradaAutomatica: widget.codiAlumneInicial.trim().isNotEmpty,
      );
    }

    final state = await OdooBackendConfigService.carregar();
    final contextLocal = await AlumneContextService.carregarContext();

    final codiClasse = state.codiClasseActual.isNotEmpty
        ? state.codiClasseActual
        : contextLocal.codiClasse;
    final codiAcces = contextLocal.codiAcces.isNotEmpty
        ? contextLocal.codiAcces
        : codiClasse;

    if (codiClasse.isEmpty && codiAcces.isEmpty) {
      return const EntrarCodiPage();
    }

    return PassaportPage(
      codiClasse: codiClasse.isNotEmpty ? codiClasse : 'PASSAPORT_LOCAL',
      codiAcces: codiAcces.isNotEmpty ? codiAcces : codiClasse,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _destinacio,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return snapshot.data!;
        }

        return const Scaffold(
          backgroundColor: Color(0xFFF7F3E8),
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
