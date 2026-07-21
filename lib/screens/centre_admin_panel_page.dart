import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/centre_admin_auth_storage_service.dart';
import '../services/institucional_odoo_service.dart';
import 'privacy_policy_page.dart';
import 'selector_rol_page.dart';

class CentreAdminPanelPage extends StatefulWidget {
  const CentreAdminPanelPage({super.key});

  @override
  State<CentreAdminPanelPage> createState() => _CentreAdminPanelPageState();
}

class _CentreAdminPanelPageState extends State<CentreAdminPanelPage> {
  final _service = InstitucionalOdooService();

  bool _carregant = true;
  bool _rankingPublicActiu = false;
  bool _notifyTeacherAccessRequestEmail = true;
  bool _guardantConfiguracio = false;
  String _token = '';
  String _centreNom = '';
  String _centreCorreu = '';
  String _centreMunicipi = '';
  String _centreNomTic = '';
  String _centreEmailTic = '';
  String _estatConfiguracio = '';
  List<Map<String, dynamic>> _solicituds = [];
  List<Map<String, dynamic>> _professorat = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final sessio = await CentreAdminAuthStorageService.carregarSessio();

    if (sessio == null) {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SelectorRolPage()),
        (route) => route.isFirst,
      );
      return;
    }

    setState(() {
      _token = sessio.token;
      _centreNom = sessio.centreNom;
      _centreCorreu = sessio.correuOficial;
      _carregant = true;
    });

    final errorsCarrega = <String>[];
    Map<String, dynamic> dadesCentre = const {};
    List<Map<String, dynamic>> solicituds = const [];
    List<Map<String, dynamic>> professorat = const [];

    try {
      dadesCentre = await _service.carregarDadesCentreAdmin(
        tokenAdmin: sessio.token,
      );
    } catch (error) {
      errorsCarrega.add(_formatErrorCarrega('dades del centre', error));
    }

    try {
      solicituds = await _service.carregarSolicitudsPendents(
        tokenAdmin: sessio.token,
      );
    } catch (error) {
      errorsCarrega.add(_formatErrorCarrega('sol·licituds', error));
    }

    try {
      professorat = await _service.carregarProfessoratVinculat(
        tokenAdmin: sessio.token,
      );
    } catch (error) {
      errorsCarrega.add(_formatErrorCarrega('professorat', error));
    }

    if (!mounted) return;

    setState(() {
      _centreNom = _readString(
        dadesCentre['nom'] ??
            dadesCentre['name'] ??
            dadesCentre['nom_centre'] ??
            sessio.centreNom,
      );
      _centreCorreu = _readString(
        dadesCentre['correu_oficial'] ??
            dadesCentre['email_oficial'] ??
            dadesCentre['email'] ??
            sessio.correuOficial,
      );
      _centreMunicipi = _readString(
        dadesCentre['municipi'] ??
            dadesCentre['poblacio'] ??
            dadesCentre['city'],
      );
      _centreNomTic = _readString(
        dadesCentre['nom_tic'] ??
            dadesCentre['tic_nom'] ??
            dadesCentre['nom_contacte_tic'] ??
            dadesCentre['persona_tic'] ??
            dadesCentre['tic_name'],
      );
      _centreEmailTic = _readString(
        dadesCentre['email_tic'] ??
            dadesCentre['tic_email'] ??
            dadesCentre['email_contacte_tic'] ??
            dadesCentre['correu_tic'] ??
            dadesCentre['contacte_tic_email'],
      );
      _rankingPublicActiu = _readBool(
        dadesCentre['ranking_public_actiu'] ??
            dadesCentre['ranking_public'] ??
            dadesCentre['ranquingPublicActiu'] ??
            _rankingPublicActiu,
      );
      _notifyTeacherAccessRequestEmail = _readBool(
        dadesCentre['notifyTeacherAccessRequestEmail'] ??
            dadesCentre['notify_teacher_access_request_email'] ??
            _notifyTeacherAccessRequestEmail,
      );
      _solicituds = solicituds;
      _professorat = professorat;
      _carregant = false;
    });

    if (errorsCarrega.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppTexts.centreAdminCarregaError}\n${errorsCarrega.join('\n')}',
          ),
        ),
      );
    }
  }

  Future<void> _acceptar(String solicitudId) async {
    try {
      final data = await _service.acceptarSolicitudProfessor(
        tokenAdmin: _token,
        solicitudId: solicitudId,
      );

      final ok = data['ok'] == true;

      if (!ok) {
        if (!mounted) return;

        final missatge = _readString(data['message']).trim();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missatge.isEmpty ? AppTexts.centreAdminAccioError : missatge,
            ),
          ),
        );
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminSolicitudAcceptada)),
      );

      await _carregar();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminAccioError)),
      );
    }
  }

  Future<void> _rebutjar(String solicitudId) async {
    try {
      final data = await _service.rebutjarSolicitudProfessor(
        tokenAdmin: _token,
        solicitudId: solicitudId,
      );

      final ok = data['ok'] == true;

      if (!ok) {
        if (!mounted) return;

        final missatge = _readString(data['message']).trim();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missatge.isEmpty ? AppTexts.centreAdminAccioError : missatge,
            ),
          ),
        );
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminSolicitudRebutjada)),
      );

      await _carregar();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminAccioError)),
      );
    }
  }

  Future<void> _canviarRankingPublic(bool value) async {
    if (_guardantConfiguracio) {
      return;
    }

    final anterior = _rankingPublicActiu;

    setState(() {
      _rankingPublicActiu = value;
      _guardantConfiguracio = true;
      _estatConfiguracio = AppTexts.centreAdminGuardant;
    });

    try {
      final data = await _service.configurarCentreAdmin(
        tokenAdmin: _token,
        rankingPublicActiu: value,
      );

      final ok = _respostaOk(data);

      if (!mounted) return;

      if (!ok) {
        final missatge = _messageBackend(data);
        setState(() {
          _rankingPublicActiu = anterior;
          _guardantConfiguracio = false;
          _estatConfiguracio = missatge.isEmpty
              ? AppTexts.centreAdminConfiguracioError
              : missatge;
        });
        return;
      }

      setState(() {
        _guardantConfiguracio = false;
        _estatConfiguracio = AppTexts.centreAdminConfiguracioActualitzada;
      });
    } on ApiClientException catch (error) {
      if (!mounted) return;

      final missatge = error.message.trim();

      setState(() {
        _rankingPublicActiu = anterior;
        _guardantConfiguracio = false;
        _estatConfiguracio = missatge.isEmpty
            ? AppTexts.centreAdminConfiguracioError
            : missatge;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _rankingPublicActiu = anterior;
        _guardantConfiguracio = false;
        _estatConfiguracio = AppTexts.centreAdminConfiguracioError;
      });
    }
  }

  Future<void> _canviarNotifyTeacherAccessRequestEmail(bool value) async {
    if (_guardantConfiguracio) {
      return;
    }

    final anterior = _notifyTeacherAccessRequestEmail;

    setState(() {
      _notifyTeacherAccessRequestEmail = value;
      _guardantConfiguracio = true;
      _estatConfiguracio = AppTexts.centreAdminGuardant;
    });

    try {
      final data = await _service.configurarCentreAdmin(
        tokenAdmin: _token,
        rankingPublicActiu: _rankingPublicActiu,
        notifyTeacherAccessRequestEmail: value,
      );

      final ok = _respostaOk(data);

      if (!mounted) return;

      if (!ok) {
        final missatge = _messageBackend(data);
        setState(() {
          _notifyTeacherAccessRequestEmail = anterior;
          _guardantConfiguracio = false;
          _estatConfiguracio = missatge.isEmpty
              ? AppTexts.centreAdminConfiguracioError
              : missatge;
        });
        return;
      }

      setState(() {
        _guardantConfiguracio = false;
        _estatConfiguracio = AppTexts.centreAdminConfiguracioActualitzada;
      });
    } on ApiClientException catch (error) {
      if (!mounted) return;

      final missatge = error.message.trim();

      setState(() {
        _notifyTeacherAccessRequestEmail = anterior;
        _guardantConfiguracio = false;
        _estatConfiguracio = missatge.isEmpty
            ? AppTexts.centreAdminConfiguracioError
            : missatge;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _notifyTeacherAccessRequestEmail = anterior;
        _guardantConfiguracio = false;
        _estatConfiguracio = AppTexts.centreAdminConfiguracioError;
      });
    }
  }

  Future<void> _editarDadesCentre() async {
    final nomController = TextEditingController(text: _centreNom);
    final correuController = TextEditingController(text: _centreCorreu);
    final municipiController = TextEditingController(text: _centreMunicipi);
    final ticNomController = TextEditingController(text: _centreNomTic);
    final ticEmailController = TextEditingController(text: _centreEmailTic);

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.centreAdminEditarDades),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.centreNomLabel,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: correuController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: AppTexts.registreCorreuOficial,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: municipiController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.centreAdminMunicipi,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ticNomController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.centreAdminNomTic,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ticEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: AppTexts.centreAdminEmailTic,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppTexts.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppTexts.guardar),
            ),
          ],
        );
      },
    );

    final nom = nomController.text.trim();
    final correu = correuController.text.trim().toLowerCase();
    final municipi = municipiController.text.trim();
    final ticNom = ticNomController.text.trim();
    final ticEmail = ticEmailController.text.trim();
    nomController.dispose();
    correuController.dispose();
    municipiController.dispose();
    ticNomController.dispose();
    ticEmailController.dispose();

    if (confirmar != true) {
      return;
    }

    if (nom.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    if (correu.isEmpty || !correu.contains('@')) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.emailNoValid)));
      return;
    }

    if (ticEmail.isNotEmpty && !ticEmail.contains('@')) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.emailNoValid)));
      return;
    }

    try {
      final data = await _service.actualitzarDadesCentreAdmin(
        tokenAdmin: _token,
        nomCentre: nom,
        correuOficial: correu,
        municipi: municipi,
        nomTic: ticNom,
        emailTic: ticEmail,
      );

      if (!mounted) return;

      final ok = _respostaOk(data);

      if (!ok) {
        final missatge = _messageBackend(data);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missatge.isEmpty ? AppTexts.centreAdminAccioError : missatge,
            ),
          ),
        );
        return;
      }

      final centre = _readMap(data['centre']);

      setState(() {
        _centreNom = _readString(centre['name'] ?? centre['nom'] ?? nom);
        _centreCorreu = _readString(
          centre['email_oficial'] ??
              centre['official_email'] ??
              centre['correu_oficial'] ??
              correu,
        );
        _centreMunicipi = _readString(centre['municipi'] ?? municipi);
        _centreNomTic = _readString(
          centre['tic_nom'] ?? centre['nom_tic'] ?? ticNom,
        );
        _centreEmailTic = _readString(
          centre['tic_email'] ?? centre['email_tic'] ?? ticEmail,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dades del centre actualitzades.')),
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message.trim())));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centreAdminAccioError)),
      );
    }
  }

  Future<void> _convidarProfessor() async {
    final nomController = TextEditingController();
    final emailController = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppTexts.centreAdminConvidarTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: AppTexts.docentNomLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: AppTexts.centreAdminEmailProfessional,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppTexts.cancelar),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(Icons.mail_outline_rounded),
              label: const Text(AppTexts.centreAdminConvidarProfessor),
            ),
          ],
        );
      },
    );

    final nom = nomController.text;
    final email = emailController.text.trim();
    nomController.dispose();
    emailController.dispose();

    if (confirmar != true) {
      return;
    }

    if (email.isEmpty || !email.contains('@')) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppTexts.campObligatori)));
      return;
    }

    try {
      final data = await _service.convidarProfessorCentre(
        tokenAdmin: _token,
        emailProfessional: email,
        nomProfessor: nom,
      );

      if (!mounted) return;

      final ok = data['ok'] == true || !data.containsKey('ok');
      final missatgeServidor = _messageBackend(data);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            missatgeServidor.isNotEmpty
                ? missatgeServidor
                : ok
                ? AppTexts.centreAdminInvitacioEnviada
                : AppTexts.centreAdminInvitacioPendentServidor,
          ),
        ),
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;

      final pendent = error.statusCode == 404 || error.statusCode == 405;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pendent
                ? AppTexts.centreAdminInvitacioPendentServidor
                : AppTexts.centreAdminAccioError,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppTexts.centreAdminInvitacioPendentServidor),
        ),
      );
    }
  }

  Future<void> _tancarSessio() async {
    await CentreAdminAuthStorageService.tancarSessio();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SelectorRolPage()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.centreAdminPanel),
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
          IconButton(
            onPressed: _carregar,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: _tancarSessio,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _carregant
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(AppTexts.centreAdminPanellInfo),
                  const SizedBox(height: 16),
                  _seccio(
                    title: AppTexts.centreAdminDadesCentre,
                    icon: Icons.apartment_rounded,
                    children: [
                      _dadaCentre(AppTexts.centreNomLabel, _centreNom),
                      _dadaCentre(
                        AppTexts.registreCorreuOficial,
                        _centreCorreu,
                      ),
                      _dadaCentre(
                        AppTexts.centreAdminMunicipi,
                        _centreMunicipi,
                      ),
                      _dadaCentre(AppTexts.centreAdminNomTic, _centreNomTic),
                      _dadaCentre(
                        AppTexts.centreAdminEmailTic,
                        _centreEmailTic,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _editarDadesCentre,
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text(AppTexts.centreAdminEditarDades),
                        ),
                      ),
                    ],
                  ),
                  _seccio(
                    title: AppTexts.centreAdminConfiguracio,
                    icon: Icons.tune_rounded,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(AppTexts.centreRanquingPublic),
                        subtitle: const Text(
                          AppTexts.centreAdminConfigRankingInfo,
                        ),
                        value: _rankingPublicActiu,
                        onChanged: _guardantConfiguracio
                            ? null
                            : _canviarRankingPublic,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          AppTexts.centreNotifyTeacherAccessRequest,
                        ),
                        subtitle: const Text(
                          AppTexts.centreNotifyTeacherAccessRequestSub,
                        ),
                        value: _notifyTeacherAccessRequestEmail,
                        onChanged: _guardantConfiguracio
                            ? null
                            : _canviarNotifyTeacherAccessRequestEmail,
                      ),
                      if (_estatConfiguracio.isNotEmpty)
                        Text(
                          _estatConfiguracio,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.black54),
                        ),
                    ],
                  ),
                  _seccio(
                    title: AppTexts.centreAdminSolicitudsPendents,
                    icon: Icons.how_to_reg_rounded,
                    children: [
                      if (_solicituds.isEmpty)
                        const Text(AppTexts.centreAdminSenseSolicituds)
                      else
                        ..._solicituds.map(_solicitudCard),
                    ],
                  ),
                  _seccio(
                    title: AppTexts.centreAdminConvidarProfessorat,
                    icon: Icons.person_add_alt_1_rounded,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: _convidarProfessor,
                          icon: const Icon(Icons.mail_outline_rounded),
                          label: const Text(
                            AppTexts.centreAdminConvidarProfessor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _seccio(
                    title: AppTexts.centreAdminProfessoratCentre,
                    icon: Icons.groups_rounded,
                    children: [
                      if (_professorat.isEmpty)
                        const Text(AppTexts.centreAdminProfessoratNoDisponible)
                      else
                        ..._professorat.map(_professorCard),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _seccio({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF3F7D58)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _dadaCentre(String label, String value) {
    final text = value.trim().isEmpty
        ? AppTexts.centreAdminNoDisponible
        : value.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _solicitudCard(Map<String, dynamic> solicitud) {
    final id = _readString(
      solicitud['id'] ??
          solicitud['solicitud_id'] ??
          solicitud['request_id'] ??
          solicitud['pending_id'],
    );
    final nom = _readString(
      solicitud['professor_nom'] ??
          solicitud['nom_professor'] ??
          solicitud['nom'] ??
          solicitud['teacher_name'],
    );
    final email = _readString(
      solicitud['professor_email'] ??
          solicitud['email_professional'] ??
          solicitud['email_oficial'] ??
          solicitud['email'] ??
          solicitud['teacher_email'],
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(nom.isEmpty ? AppTexts.professorat : nom),
        subtitle: Text(email),
        trailing: Wrap(
          spacing: 8,
          children: [
            IconButton(
              onPressed: id.isEmpty ? null : () => _acceptar(id),
              icon: const Icon(Icons.check_circle_rounded, color: Colors.green),
              tooltip: AppTexts.acceptar,
            ),
            IconButton(
              onPressed: id.isEmpty ? null : () => _rebutjar(id),
              icon: const Icon(Icons.cancel_rounded, color: Colors.red),
              tooltip: AppTexts.rebutjar,
            ),
          ],
        ),
      ),
    );
  }

  Widget _professorCard(Map<String, dynamic> professor) {
    final nom = _readString(
      professor['nom'] ??
          professor['nom_professor'] ??
          professor['name'] ??
          professor['teacher_name'],
    );
    final email = _readString(
      professor['email'] ??
          professor['email_professional'] ??
          professor['email_oficial'] ??
          professor['teacher_email'],
    );
    final rol = _readString(professor['rol'] ?? professor['role']);
    final actiu = _readBool(
      professor['actiu'] ??
          professor['active'] ??
          professor['is_active'] ??
          true,
    );
    final classes = _readClasses(professor['classes'] ?? professor['grups']);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.person_rounded,
                color: Color(0xFF3F7D58),
              ),
              title: Text(nom.isEmpty ? AppTexts.professorat : nom),
              subtitle: Text(email),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _xip('${AppTexts.centreAdminRol}: ${rol.isEmpty ? '-' : rol}'),
                _xip(
                  '${AppTexts.centreAdminEstat}: ${actiu ? AppTexts.docentActiu : AppTexts.docentInactiu}',
                ),
                if (classes.isNotEmpty)
                  _xip(
                    '${AppTexts.centreAdminClassesAssociades}: ${classes.join(', ')}',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _accioFutura(Icons.manage_accounts_rounded, 'Editar rol'),
                _accioFutura(
                  actiu
                      ? Icons.pause_circle_rounded
                      : Icons.play_circle_rounded,
                  actiu ? 'Desactivar' : 'Activar',
                ),
                _accioFutura(Icons.class_rounded, 'Veure classes'),
                _accioFutura(Icons.link_off_rounded, 'Llevar accés'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _xip(String text) {
    return Chip(
      label: Text(text),
      backgroundColor: const Color(0xFFE9F1E7),
      side: BorderSide.none,
    );
  }

  Widget _accioFutura(IconData icon, String label) {
    return OutlinedButton.icon(
      onPressed: null,
      icon: Icon(icon),
      label: Text(label),
    );
  }

  List<String> _readClasses(dynamic value) {
    if (value is List) {
      return value
          .map((item) {
            if (item is Map) {
              return _readString(
                item['nom'] ??
                    item['name'] ??
                    item['nom_classe'] ??
                    item['codi'],
              );
            }

            return _readString(item);
          })
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }

    final text = _readString(value).trim();
    return text.isEmpty ? const [] : [text];
  }

  String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
  }

  Map<String, dynamic> _readMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return const {};
  }

  bool _readBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value != 0;
    }

    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }

    return false;
  }

  bool _respostaOk(Map<String, dynamic> data) {
    if (data['ok'] == true || data['success'] == true) {
      return true;
    }

    final status = _readString(data['status']).trim().toLowerCase();
    if (status == 'ok' || status == 'success' || status == 'done') {
      return true;
    }

    if (data['ok'] == false || data['success'] == false) {
      return false;
    }

    return !data.containsKey('error');
  }

  String _messageBackend(Map<String, dynamic> data) {
    final direct = _readString(data['message']).trim().isNotEmpty
        ? _readString(data['message']).trim()
        : _readString(data['detail']).trim();

    if (direct.isNotEmpty) {
      return direct;
    }

    final error = data['error'];

    if (error is String) {
      return error.trim();
    }

    if (error is Map) {
      final errorMap = Map<String, dynamic>.from(error);
      final nested = _readString(errorMap['message']).trim().isNotEmpty
          ? _readString(errorMap['message']).trim()
          : _readString(errorMap['detail']).trim();
      return nested;
    }

    return '';
  }

  String _formatErrorCarrega(String apartat, Object error) {
    if (error is ApiClientException) {
      final status = error.statusCode == null ? '' : ' (${error.statusCode})';
      final missatge = error.message.trim().isEmpty
          ? AppTexts.centreAdminAccioError
          : error.message.trim();
      return '$apartat$status: $missatge';
    }

    return '$apartat: ${AppTexts.centreAdminAccioError}';
  }
}
