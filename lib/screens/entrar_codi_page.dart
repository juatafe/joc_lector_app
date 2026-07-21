import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/app_texts.dart';
import '../models/odoo_sync.dart';
import '../services/alumne_context_service.dart';
import '../services/classes_storage_service.dart';
import '../services/institucional_odoo_service.dart';
import '../services/llibres_storage_service.dart';
import '../services/odoo_backend_config_service.dart';
import '../services/odoo_sync_service.dart';
import '../services/passaport_personal_storage_service.dart';
import '../services/privacy_consent_service.dart';
import 'passaport_page.dart';
import 'privacy_policy_page.dart';

class EntrarCodiPage extends StatefulWidget {
  const EntrarCodiPage({
    super.key,
    this.codiClasseInicial = '',
    this.codiAlumneInicial = '',
    this.nomVisibleInicial = '',
    this.entradaAutomatica = false,
  });

  final String codiClasseInicial;
  final String codiAlumneInicial;
  final String nomVisibleInicial;
  final bool entradaAutomatica;

  @override
  State<EntrarCodiPage> createState() => _EntrarCodiPageState();
}

class _EntrarCodiPageState extends State<EntrarCodiPage> {
  final TextEditingController _codiController = TextEditingController();
  final TextEditingController _nomVisibleController = TextEditingController();
  final _institucionalService = InstitucionalOdooService();
  late final String _codiClasseInicial = widget.codiClasseInicial
      .trim()
      .toUpperCase();

  bool _requerixPrivacitatPrimeraVinculacio = false;
  bool _acceptaPrivacitatPrimeraVinculacio = false;
  bool _entradaAutomaticaIntentada = false;
  bool _validant = false;
  String _privacyVersion = PrivacyConsentService.defaultPrivacyVersion;

  @override
  void initState() {
    super.initState();
    final codiAlumne = widget.codiAlumneInicial.trim().toUpperCase();

    if (widget.nomVisibleInicial.trim().isNotEmpty) {
      _nomVisibleController.text = widget.nomVisibleInicial.trim();
    }

    if (codiAlumne.isNotEmpty) {
      _codiController.text = codiAlumne;
    }

    _carregarEstatPrivacitat();
  }

  @override
  void dispose() {
    _codiController.dispose();
    _nomVisibleController.dispose();
    super.dispose();
  }

  Future<void> _carregarEstatPrivacitat() async {
    final consent = await PrivacyConsentService.carregar();
    final jaAcceptadaPrimeraVinculacio =
        await PrivacyConsentService.teAcceptadaPrimeraVinculacioOdoo();
    final versio = await _institucionalService.obtenirVersioPrivacitatActiva();
    final state = await OdooBackendConfigService.carregar();
    final teSessioOdooActiva =
        state.alumneToken.isNotEmpty &&
        state.appUid.isNotEmpty &&
        state.codiClasseActual.isNotEmpty;

    if (!mounted) return;

    setState(() {
      _requerixPrivacitatPrimeraVinculacio =
          !(consent.accepted || jaAcceptadaPrimeraVinculacio) &&
          !teSessioOdooActiva;
      _privacyVersion = versio;
    });

    _intentarEntradaAutomatica();
  }

  void _intentarEntradaAutomatica() {
    if (_entradaAutomaticaIntentada ||
        !widget.entradaAutomatica ||
        _codiController.text.trim().isEmpty ||
        _requerixPrivacitatPrimeraVinculacio) {
      return;
    }

    _entradaAutomaticaIntentada = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _continuar();
    });
  }

  Future<void> _continuar() async {
    if (_validant) return;

    final codi = _codiController.text.trim().toUpperCase();
    final usuari = _nomVisibleController.text.trim();
    final esEntradaQr = _codiClasseInicial.isNotEmpty;

    if (codi.isEmpty || (!esEntradaQr && usuari.isEmpty)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    setState(() {
      _validant = true;
    });

    try {
      await _continuarAmbCodi(codi);
    } finally {
      if (mounted) {
        setState(() {
          _validant = false;
        });
      }
    }
  }

  Future<void> _continuarAmbCodi(String codi) async {
    final codiClasseQr = _codiClasseInicial;

    final resultatLocal = await ClassesStorageService.buscarPerCodiAlumne(codi);
    final resultatLocalFiltrat =
        resultatLocal != null &&
            (codiClasseQr.isEmpty ||
                resultatLocal.classe.codi.toUpperCase() == codiClasseQr)
        ? resultatLocal
        : null;
    final sync = OdooSyncService();
    final teBackend = await sync.teBackendConfigurat();

    if (!mounted) return;

    if (teBackend) {
      if (_requerixPrivacitatPrimeraVinculacio &&
          !_acceptaPrivacitatPrimeraVinculacio) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.privacyAcceptarObligatori)),
        );
        return;
      }

      try {
        final resultatOdoo = await _buscarEnOdoo(
          codi,
          codiClasse: codiClasseQr,
          privacyAccepted: true,
          privacyVersion: _privacyVersion,
        );

        if (resultatOdoo != null) {
          if (_requerixPrivacitatPrimeraVinculacio) {
            await PrivacyConsentService.marcarPrimeraVinculacioOdooAcceptada(
              version: _privacyVersion,
            );

            if (mounted) {
              setState(() {
                _requerixPrivacitatPrimeraVinculacio = false;
              });
            }
          }

          await _activarContextCodis(
            codiClasse: resultatOdoo.classe.codi,
            codiAcces: resultatOdoo.alumne.codiAcces,
          );

          if (!mounted) return;

          await _anarPassaport(
            codiClasse: resultatOdoo.classe.codi,
            codiAcces: resultatOdoo.alumne.codiAcces,
            alumneId: resultatOdoo.alumne.idLlista,
            alumneEtiqueta: resultatOdoo.alumne.etiqueta,
          );
          return;
        }

        if (resultatLocalFiltrat != null) {
          final continuarLocal = await _preguntarContinuarLocal(
            missatge:
                'El codi no s’ha trobat al centre. Vols continuar en mode local/offline?',
          );

          if (continuarLocal == true) {
            await OdooBackendConfigService.netejarSessioAlumne();
            await _activarContextCodis(
              codiClasse: resultatLocalFiltrat.classe.codi,
              codiAcces: resultatLocalFiltrat.alumne.codiAcces,
            );

            if (!mounted) return;

            await _anarPassaport(
              codiClasse: resultatLocalFiltrat.classe.codi,
              codiAcces: resultatLocalFiltrat.alumne.codiAcces,
              alumneId: resultatLocalFiltrat.alumne.idLlista,
              alumneEtiqueta: resultatLocalFiltrat.alumne.etiqueta,
            );
          }

          return;
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppTexts.codiLecturaNoTrobat)),
        );
        return;
      } catch (_) {
        if (resultatLocalFiltrat != null) {
          final continuarLocal = await _preguntarContinuarLocal(
            missatge:
                'Ara no hem pogut connectar amb el centre. Vols continuar en mode local/offline?',
          );

          if (continuarLocal == true) {
            await OdooBackendConfigService.netejarSessioAlumne();
            await _activarContextCodis(
              codiClasse: resultatLocalFiltrat.classe.codi,
              codiAcces: resultatLocalFiltrat.alumne.codiAcces,
            );

            if (!mounted) return;

            await _anarPassaport(
              codiClasse: resultatLocalFiltrat.classe.codi,
              codiAcces: resultatLocalFiltrat.alumne.codiAcces,
              alumneId: resultatLocalFiltrat.alumne.idLlista,
              alumneEtiqueta: resultatLocalFiltrat.alumne.etiqueta,
            );
          }

          return;
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              codiClasseQr.isEmpty
                  ? 'No s’ha pogut connectar amb el centre i no hi ha context local per a este codi.'
                  : 'No s’ha pogut connectar amb el centre per validar este QR. Revisa la connexió i torna-ho a intentar.',
            ),
          ),
        );
        return;
      }
    }

    if (resultatLocalFiltrat == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.codiLecturaNoTrobat)),
      );
      return;
    }

    await OdooBackendConfigService.netejarSessioAlumne();
    await _activarContextCodis(
      codiClasse: resultatLocalFiltrat.classe.codi,
      codiAcces: resultatLocalFiltrat.alumne.codiAcces,
    );

    if (!mounted) return;

    await _anarPassaport(
      codiClasse: resultatLocalFiltrat.classe.codi,
      codiAcces: resultatLocalFiltrat.alumne.codiAcces,
      alumneId: resultatLocalFiltrat.alumne.idLlista,
      alumneEtiqueta: resultatLocalFiltrat.alumne.etiqueta,
    );
  }

  Future<void> _activarContextCodis({
    required String codiClasse,
    required String codiAcces,
  }) {
    return AlumneContextService.guardarContext(
      codiClasse: codiClasse,
      codiAcces: codiAcces,
    );
  }

  Future<bool?> _preguntarContinuarLocal({required String missatge}) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Continuar en local?'),
          content: Text(missatge),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Continuar en local'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _anarPassaport({
    required String codiClasse,
    required String codiAcces,
    String alumneId = '',
    String alumneEtiqueta = '',
  }) async {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PassaportPage(
          codiClasse: codiClasse,
          codiAcces: codiAcces,
          alumneId: alumneId,
          alumneEtiqueta: alumneEtiqueta,
        ),
      ),
    );
  }

  Future<AccesAlumneOdoo?> _buscarEnOdoo(
    String codi, {
    String codiClasse = '',
    required bool privacyAccepted,
    required String privacyVersion,
  }) async {
    final sync = OdooSyncService();

    if (!await sync.teBackendConfigurat()) {
      return null;
    }

    final acces = await sync.buscarAlumnePerCodi(
      codi,
      codiClasse: codiClasse,
      nomVisible: _nomVisibleController.text,
      privacyAccepted: privacyAccepted,
      privacyVersion: privacyVersion,
    );

    if (acces == null) {
      return null;
    }

    if (acces.classe.codi.trim().isEmpty ||
        acces.alumne.codiAcces.trim().isEmpty) {
      return null;
    }

    final locals = await PassaportPersonalStorageService.carregarLlibres();

    if (locals.isNotEmpty) {
      final confirmar = await _confirmarVinculacioNovaClasse();

      if (confirmar != true) {
        return null;
      }
    }

    await ClassesStorageService.actualitzarClasse(acces.classe);

    if (acces.lectures.isNotEmpty) {
      await LlibresStorageService.guardarLlibres(
        codiClasse: acces.alumne.codiAcces,
        llibres: acces.lectures,
      );
    }

    if (acces.passaportHistoric.isNotEmpty) {
      final fusionats = PassaportPersonalStorageService.fusionar(
        base: locals,
        entrants: acces.passaportHistoric,
      );

      await PassaportPersonalStorageService.guardarLlibres(fusionats);
    }

    return acces;
  }

  Future<bool?> _confirmarVinculacioNovaClasse() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Conservar passaport lector?'),
          content: const Text(
            'Ja tens lectures guardades en este dispositiu. '
            'Les conservarem i les vincularem a la nova classe sense duplicar-les.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Ara no'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.authentication,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.entrarPassaportTitle),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical -
                  kToolbarHeight -
                  48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.qr_code_rounded,
                  size: 80,
                  color: Color(0xFF3F7D58),
                ),
                const SizedBox(height: 24),
                Text(
                  AppTexts.entrarCodiLecturaTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppTexts.entrarCodiLecturaSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: const _PrivacyAlumnatText(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppTexts.importarPassaportDespresInfo,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _nomVisibleController,
                  enabled: !_validant,
                  decoration: const InputDecoration(
                    labelText: AppTexts.usuariAlumneLabel,
                    hintText: AppTexts.usuariAlumneHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codiController,
                  enabled: !_validant,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: AppTexts.codiLecturaLabel,
                    hintText: AppTexts.codiLecturaHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.tag_rounded),
                  ),
                ),
                if (_requerixPrivacitatPrimeraVinculacio) ...[
                  const SizedBox(height: 12),
                  Text(
                    AppTexts.privacyPrimeraVinculacioInfo,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                  CheckboxListTile(
                    value: _acceptaPrivacitatPrimeraVinculacio,
                    onChanged: _validant
                        ? null
                        : (value) {
                            setState(() {
                              _acceptaPrivacitatPrimeraVinculacio =
                                  value ?? false;
                            });
                          },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(AppTexts.privacyAcceptarCheck),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: Text(
                      AppTexts.privacyMenorsInfo,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black45,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _validant
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const PrivacyPolicyPage(),
                              ),
                            );
                          },
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text(AppTexts.privacyLlegir),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _validant ? null : _continuar,
                  icon: _validant
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login_rounded),
                  label: Text(
                    _validant ? 'Entrant...' : AppTexts.entrarAmbUsuariICodi,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _obrirCorreuPrivacitat() async {
  final uri = Uri(
    scheme: 'mailto',
    path: 'juatafe@upv.es',
    queryParameters: const {'subject': 'Joc Lector - dades personals'},
  );

  await launchUrl(uri);
}

class _PrivacyAlumnatText extends StatelessWidget {
  const _PrivacyAlumnatText();

  @override
  Widget build(BuildContext context) {
    const text = AppTexts.privacyAlumnatResum;
    const link = 'escriure ací';
    final parts = text.split(link);
    final style = Theme.of(context).textTheme.bodySmall;

    if (parts.length != 2) {
      return Text(text, style: style);
    }

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: parts.first),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: InkWell(
              onTap: _obrirCorreuPrivacitat,
              child: Text(
                link,
                style: style?.copyWith(
                  color: const Color(0xFF2F7D4F),
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          TextSpan(text: parts.last),
        ],
      ),
    );
  }
}
