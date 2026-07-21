import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/alumne_context_service.dart';
import '../services/llibres_storage_service.dart';
import '../services/odoo_api_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../services/passaport_personal_storage_service.dart';
import 'privacy_policy_page.dart';

class AlumneImportPassaportPage extends StatefulWidget {
  const AlumneImportPassaportPage({super.key});

  @override
  State<AlumneImportPassaportPage> createState() =>
      _AlumneImportPassaportPageState();
}

class _AlumneImportPassaportPageState extends State<AlumneImportPassaportPage> {
  final _codiController = TextEditingController();
  final _api = OdooApiService();

  bool _guardant = false;
  bool _teSessioAlumne = false;
  String _token = '';
  String _appUid = '';

  @override
  void initState() {
    super.initState();
    _carregarSessio();
  }

  @override
  void dispose() {
    _codiController.dispose();
    super.dispose();
  }

  Future<void> _carregarSessio() async {
    final state = await OdooBackendConfigService.carregar();

    if (!mounted) return;

    setState(() {
      _token = state.alumneToken;
      _appUid = state.appUid;
      _teSessioAlumne =
          state.alumneToken.isNotEmpty &&
          state.appUid.isNotEmpty &&
          state.codiClasseActual.isNotEmpty;
    });
  }

  Future<void> _importar() async {
    final codi = _codiController.text.trim();

    if (codi.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    if (!_teSessioAlumne) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.importarPassaportCalSessio)),
      );
      return;
    }

    setState(() {
      _guardant = true;
    });

    try {
      await _api.importarPassaportAnterior(
        token: _token,
        appUid: _appUid,
        codiImportacio: codi,
      );

      await _actualitzarPassaportImportat();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.passaportImportat)));
      Navigator.of(context).pop(true);
    } on ApiClientException catch (error) {
      if (!mounted) return;

      final missatge = error.statusCode == 404 || error.statusCode == 405
          ? AppTexts.importarPassaportAnteriorPendent
          : error.message;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(missatge)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppTexts.importarPassaportAnteriorPendent),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardant = false;
        });
      }
    }
  }

  Future<void> _actualitzarPassaportImportat() async {
    final passaportServidor = await _api.carregarPassaport(
      token: _token,
      appUid: _appUid,
    );

    if (passaportServidor.isEmpty) {
      return;
    }

    final passaportLocal =
        await PassaportPersonalStorageService.carregarLlibres();
    final fusionat = PassaportPersonalStorageService.fusionar(
      base: passaportLocal,
      entrants: passaportServidor,
    );

    await PassaportPersonalStorageService.guardarLlibres(fusionat);

    final contextLocal = await AlumneContextService.carregarContext();
    final codiStorage = contextLocal.codiAcces.isNotEmpty
        ? contextLocal.codiAcces
        : contextLocal.codiClasse;

    if (codiStorage.isNotEmpty) {
      final llibresClasse = await LlibresStorageService.carregarLlibres(
        codiStorage,
      );
      final fusionatClasse = PassaportPersonalStorageService.fusionar(
        base: llibresClasse,
        entrants: passaportServidor,
      );

      await LlibresStorageService.guardarLlibres(
        codiClasse: codiStorage,
        llibres: fusionatClasse,
        sincronitzar: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.importarPassaportAnterior),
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
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(
              Icons.move_to_inbox_rounded,
              size: 76,
              color: Color(0xFF3F7D58),
            ),
            const SizedBox(height: 18),
            Text(
              AppTexts.importarPassaportAnterior,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              AppTexts.importarPassaportAnteriorInfo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (!_teSessioAlumne) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text(AppTexts.importarPassaportCalSessio),
                  subtitle: const Text(AppTexts.alumneDemanarCodiDocent),
                ),
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              controller: _codiController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: AppTexts.codiImportacioLabel,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key_rounded),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardant ? null : _importar,
              icon: _guardant
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.move_to_inbox_rounded),
              label: const Text(AppTexts.importarPassaportAnterior),
            ),
          ],
        ),
      ),
    );
  }
}
