import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/odoo_sync.dart';
import '../services/odoo_api_service.dart';
import '../services/odoo_backend_config_service.dart';
import 'entrar_codi_page.dart';

class RankingAlumnePage extends StatefulWidget {
  const RankingAlumnePage({super.key});

  @override
  State<RankingAlumnePage> createState() => _RankingAlumnePageState();
}

class _RankingAlumnePageState extends State<RankingAlumnePage> {
  OdooRankingMeu? _ranking;
  String _error = '';
  bool _carregant = true;
  bool _senseSessio = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregant = true;
      _error = '';
      _senseSessio = false;
    });

    try {
      final state = await OdooBackendConfigService.carregar();

      if (state.alumneToken.isEmpty || state.appUid.isEmpty) {
        if (!mounted) {
          return;
        }

        setState(() {
          _ranking = null;
          _carregant = false;
          _senseSessio = true;
        });

        return;
      }

      final ranking = await OdooApiService().carregarRankingMeu(
        token: state.alumneToken,
        appUid: state.appUid,
      );

      if (!mounted) return;

      setState(() {
        _ranking = ranking;
        _carregant = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _carregant = false;
      });
    }
  }

  Widget _linia(String text, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF3F7D58)),
        title: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ranking = _ranking;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.laMeuaPosicio),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: _carregar,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualitzar',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _carregant
              ? const Center(child: CircularProgressIndicator())
              : _senseSessio
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.link_off_rounded,
                        size: 72,
                        color: Color(0xFF3F7D58),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppTexts.rankingSenseSessioTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppTexts.rankingSenseSessioSubtitle,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EntrarCodiPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.qr_code_rounded),
                        label: const Text(AppTexts.connectarAmbCodiCentre),
                      ),
                    ],
                  ),
                )
              : ranking == null
              ? Center(
                  child: Text(
                    _error.isEmpty
                        ? 'Encara no hi ha dades de posició.'
                        : 'No s’ha pogut carregar la posició.\n$_error',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 80,
                      color: Color(0xFF3F7D58),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppTexts.laMeuaPosicio,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    _linia(
                      'Tens ${ranking.puntsTotals} punts totals.',
                      Icons.stars_rounded,
                    ),
                    _linia(
                      'Estàs en la posició ${ranking.posicioClasse} de ${ranking.totalClasse} de la teua classe.',
                      Icons.class_rounded,
                    ),
                    _linia(
                      'Estàs en la posició ${ranking.posicioCentre} de ${ranking.totalCentre} del centre.',
                      Icons.apartment_rounded,
                    ),
                    _linia(
                      'Estàs en la posició ${ranking.posicioGlobal} de ${ranking.totalGlobal} del rànquing global.',
                      Icons.public_rounded,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
