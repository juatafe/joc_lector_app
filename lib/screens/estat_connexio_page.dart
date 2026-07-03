import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../i18n/app_texts.dart';
import '../models/docent_session.dart';
import '../models/odoo_backend_state.dart';
import '../services/auth_storage_service.dart';
import '../services/odoo_api_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import '../widgets/joc_stat_card.dart';

class EstatConnexioPage extends StatefulWidget {
  const EstatConnexioPage({super.key});

  @override
  State<EstatConnexioPage> createState() => _EstatConnexioPageState();
}

class _EstatConnexioPageState extends State<EstatConnexioPage> {
  final _baseUrlController = TextEditingController();
  DocentSession? _session;
  OdooBackendState? _odooState;
  bool _carregant = true;

  @override
  void dispose() {
    _baseUrlController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _carregarSessio();
  }

  Future<void> _carregarSessio() async {
    final session = await AuthStorageService.carregarSessio();
    final odooState = await OdooBackendConfigService.carregar();

    if (!mounted) return;

    _baseUrlController.text = odooState.baseUrl;

    setState(() {
      _session = session;
      _odooState = odooState;
      _carregant = false;
    });
  }

  Future<void> _guardarUrl() async {
    final state = _odooState ?? await OdooBackendConfigService.carregar();
    final actualitzat = state.copyWith(baseUrl: _baseUrlController.text.trim());

    await OdooBackendConfigService.guardar(actualitzat);

    if (!mounted) return;

    setState(() {
      _odooState = actualitzat;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuració d’Odoo guardada.')),
    );
  }

  Future<void> _provarConnexio() async {
    await _guardarUrl();

    try {
      await OdooApiService().health();
      final state = await OdooBackendConfigService.carregar();

      if (!mounted) return;

      setState(() {
        _odooState = state;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connexió amb Odoo correcta.')),
      );
    } catch (error) {
      await OdooBackendConfigService.marcarError(error.toString());
      final state = await OdooBackendConfigService.carregar();

      if (!mounted) return;

      setState(() {
        _odooState = state;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut connectar amb Odoo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final odooState = _odooState;
    final baseUrl = odooState?.baseUrl.trim() ?? ApiConfig.baseUrl;
    final teBackend = baseUrl.isNotEmpty;
    final session = _session;
    final tokenActiu = session?.accessToken.trim().isNotEmpty ?? false;

    return JocPage(
      title: AppTexts.estatConnexioTitle,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const JocHeader(
                  icon: Icons.info_outline_rounded,
                  title: AppTexts.estatConnexioTitle,
                  subtitle: AppTexts.estatConnexioSubtitle,
                  compact: true,
                ),
                const SizedBox(height: 16),
                JocStatCard(
                  icon: teBackend
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_off_rounded,
                  title: teBackend
                      ? AppTexts.modeServidor
                      : AppTexts.modeDemoLocal,
                  subtitle: AppTexts.connexioModeActual,
                  color: teBackend ? JocColors.green : JocColors.warning,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.dns_rounded,
                  title: teBackend ? baseUrl : AppTexts.backendNoConfigurat,
                  subtitle: AppTexts.connexioBackend,
                  color: teBackend ? JocColors.green : JocColors.info,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _baseUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL base Odoo',
                    hintText: 'https://odoo.exemple.com',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _guardarUrl,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Guardar URL'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _provarConnexio,
                        icon: const Icon(Icons.cloud_done_rounded),
                        label: const Text('Provar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: odooState?.ultimaConnexioOk == true
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_queue_rounded,
                  title: odooState?.ultimaConnexioOk == true
                      ? 'Odoo respon'
                      : 'Sense comprovació correcta',
                  subtitle: odooState?.ultimError.isNotEmpty == true
                      ? odooState!.ultimError
                      : 'Estat Odoo',
                  color: odooState?.ultimaConnexioOk == true
                      ? JocColors.green
                      : JocColors.warning,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.phone_android_rounded,
                  title: odooState?.appUid ?? '',
                  subtitle: 'app_uid alumne',
                  color: JocColors.info,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.person_rounded,
                  title: session?.email ?? AppTexts.senseSessioActiva,
                  subtitle: AppTexts.sessioDocent,
                  color: session == null ? JocColors.info : JocColors.green,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.badge_rounded,
                  title: session?.rol ?? AppTexts.senseSessioActiva,
                  subtitle: AppTexts.rolDocent,
                  color: session == null ? JocColors.info : JocColors.green,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.key_rounded,
                  title: tokenActiu
                      ? AppTexts.tokenActiu
                      : AppTexts.tokenNoDisponible,
                  subtitle: AppTexts.estatToken,
                  color: tokenActiu ? JocColors.green : JocColors.info,
                ),
              ],
            ),
    );
  }
}
