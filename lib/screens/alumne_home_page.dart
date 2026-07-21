import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/alumne_context_service.dart';
import '../services/odoo_backend_config_service.dart';
import 'alumne_import_passaport_page.dart';
import 'cataleg_llibres_page.dart';
import 'entrar_codi_page.dart';
import 'passaport_page.dart';
import 'privacy_policy_page.dart';
import 'ranking_alumne_page.dart';

class AlumneHomePage extends StatefulWidget {
  const AlumneHomePage({super.key});

  @override
  State<AlumneHomePage> createState() => _AlumneHomePageState();
}

class _AlumneHomePageState extends State<AlumneHomePage> {
  bool _teSessioOdooActiva = false;
  String _codiClasseActual = '';
  String _codiAccesActiu = '';
  String _centreNomActual = '';
  String _classeNomActual = '';
  String _codiEntradaActual = '';

  @override
  void initState() {
    super.initState();
    _carregarSessio();
  }

  Future<void> _carregarSessio() async {
    final state = await OdooBackendConfigService.carregar();
    final contextLocal = await AlumneContextService.carregarContext();

    final codiClasseActiu = state.codiClasseActual.isNotEmpty
        ? state.codiClasseActual
        : contextLocal.codiClasse;
    final codiAccesActiu = contextLocal.codiAcces.isNotEmpty
        ? contextLocal.codiAcces
        : codiClasseActiu;

    if (!mounted) {
      return;
    }

    setState(() {
      _teSessioOdooActiva =
          state.alumneToken.isNotEmpty &&
          state.appUid.isNotEmpty &&
          state.codiClasseActual.isNotEmpty;
      _codiClasseActual = codiClasseActiu;
      _codiAccesActiu = codiAccesActiu;
      _centreNomActual = state.centreNomActual;
      _classeNomActual = state.classeNomActual;
      _codiEntradaActual = state.codiEntradaActual;
    });
  }

  Future<void> _obrirCataleg() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CatalegLlibresPage()));
    await _carregarSessio();
  }

  Future<void> _obrirPassaport() async {
    final codiClasse = _codiClasseActual.isNotEmpty
        ? _codiClasseActual
        : 'PASSAPORT_LOCAL';
    final codiAcces = _codiAccesActiu.isNotEmpty ? _codiAccesActiu : codiClasse;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PassaportPage(codiClasse: codiClasse, codiAcces: codiAcces),
      ),
    );
    await _carregarSessio();
  }

  Future<void> _entrarAmbCodiClasse() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EntrarCodiPage()));
    await _carregarSessio();
  }

  Future<void> _obrirPosicio() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RankingAlumnePage()));
    await _carregarSessio();
  }

  Future<void> _importarPassaportAnterior() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AlumneImportPassaportPage()),
    );
    await _carregarSessio();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.alumneZonaTitle),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
              );
            },
            icon: const Icon(Icons.privacy_tip_rounded),
            tooltip: AppTexts.privacyObrir,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              const Icon(
                Icons.school_rounded,
                size: 80,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 18),
              Text(
                AppTexts.alumneZonaTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(AppTexts.alumneZonaSubtitle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (!_teSessioOdooActiva) ...[
                _AccesAlumnatTancatCard(
                  onEntrar: _entrarAmbCodiClasse,
                  onImportar: _importarPassaportAnterior,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _entrarAmbCodiClasse,
                  icon: const Icon(Icons.login_rounded),
                  label: const Text(AppTexts.entrarAmbUsuariICodi),
                ),
                OutlinedButton.icon(
                  onPressed: _importarPassaportAnterior,
                  icon: const Icon(Icons.move_to_inbox_rounded),
                  label: const Text(AppTexts.importarPassaportAnterior),
                ),
                const SizedBox(height: 16),
                const Text(
                  AppTexts.alumneDemanarCodiDocent,
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFF3F7D58),
                    ),
                    title: const Text(AppTexts.alumneConnectatCentre),
                    subtitle: Text(
                      'Centre: ${_centreNomActual.isNotEmpty ? _centreNomActual : _codiClasseActual}\n'
                      'Classe: ${_classeNomActual.isNotEmpty ? _classeNomActual : _codiClasseActual}\n'
                      'Codi: ${_codiEntradaActual.isNotEmpty ? _codiEntradaActual : _codiClasseActual}',
                    ),
                    isThreeLine: true,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.library_books_rounded),
                    title: const Text(AppTexts.alumneCatalegGlobal),
                    subtitle: const Text(AppTexts.alumneCatalegGlobalSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _obrirCataleg,
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.auto_stories_rounded),
                    title: const Text(AppTexts.passaportTitle),
                    subtitle: const Text(AppTexts.alumnePassaportSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _obrirPassaport,
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.emoji_events_rounded),
                    title: const Text(AppTexts.laMeuaPosicio),
                    subtitle: const Text(AppTexts.alumnePosicioSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _obrirPosicio,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _entrarAmbCodiClasse,
                  icon: const Icon(Icons.qr_code_rounded),
                  label: const Text(AppTexts.entrarAmbUsuariICodi),
                ),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: _entrarAmbCodiClasse,
                    child: const Text(AppTexts.canviarClasseConnectarAltreCodi),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AccesAlumnatTancatCard extends StatelessWidget {
  const _AccesAlumnatTancatCard({
    required this.onEntrar,
    required this.onImportar,
  });

  final VoidCallback onEntrar;
  final VoidCallback onImportar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: Color(0xFF3F7D58)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppTexts.alumneAccesTancatTitle,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(AppTexts.alumneAccesTancatText),
            const SizedBox(height: 12),
            const Text(AppTexts.importarPassaportAnteriorInfo),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onEntrar,
                  icon: const Icon(Icons.login_rounded),
                  label: const Text(AppTexts.entrarAmbUsuariICodi),
                ),
                OutlinedButton.icon(
                  onPressed: onImportar,
                  icon: const Icon(Icons.move_to_inbox_rounded),
                  label: const Text(AppTexts.importarPassaportAnterior),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
