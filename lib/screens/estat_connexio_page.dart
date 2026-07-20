import 'package:flutter/material.dart';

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
  DocentSession? _session;
  OdooBackendState? _odooState;
  bool _carregant = true;
  bool _comprovant = false;

  @override
  void initState() {
    super.initState();
    _carregarSessio(comprovarServidor: true);
  }

  Future<void> _carregarSessio({bool comprovarServidor = false}) async {
    setState(() {
      _carregant = _session == null && _odooState == null;
      _comprovant = comprovarServidor;
    });

    if (comprovarServidor) {
      try {
        await OdooApiService().health();
      } catch (_) {
        await OdooBackendConfigService.marcarError(
          'No s’ha pogut comprovar la connexió amb Joc Lector.',
        );
      }
    }

    final session = await AuthStorageService.carregarSessio();
    final odooState = await OdooBackendConfigService.carregar();

    if (!mounted) return;

    setState(() {
      _session = session;
      _odooState = odooState;
      _carregant = false;
      _comprovant = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final odooState = _odooState;
    final teBackend = odooState?.baseUrl.trim().isNotEmpty == true;
    final servidorOk = odooState?.ultimaConnexioOk == true;
    final session = _session;

    return JocPage(
      title: AppTexts.estatConnexioTitle,
      actions: [
        IconButton(
          onPressed: _comprovant
              ? null
              : () => _carregarSessio(comprovarServidor: true),
          icon: _comprovant
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded),
          tooltip: 'Actualitzar',
        ),
      ],
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const JocHeader(
                  icon: Icons.info_outline_rounded,
                  title: AppTexts.estatConnexioTitle,
                  subtitle: AppTexts.connexioSenseAccio,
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
                  icon: servidorOk
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_queue_rounded,
                  title: servidorOk
                      ? AppTexts.connexioServidorActiu
                      : AppTexts.connexioServidorNoComprovat,
                  subtitle: odooState?.ultimError.isNotEmpty == true
                      ? odooState!.ultimError
                      : AppTexts.connexioBackend,
                  color: servidorOk ? JocColors.green : JocColors.info,
                ),
                const SizedBox(height: 8),
                JocStatCard(
                  icon: Icons.person_rounded,
                  title: session?.email ?? AppTexts.senseSessioActiva,
                  subtitle: session == null
                      ? AppTexts.sessioDocent
                      : AppTexts.connexioSessioActiva,
                  color: session == null ? JocColors.info : JocColors.green,
                ),
                if (session != null) ...[
                  const SizedBox(height: 8),
                  JocStatCard(
                    icon: Icons.badge_rounded,
                    title: session.rol,
                    subtitle: AppTexts.rolDocent,
                    color: JocColors.green,
                  ),
                ],
              ],
            ),
    );
  }
}
