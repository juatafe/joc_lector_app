import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../services/api_client.dart';
import '../services/institucional_odoo_service.dart';
import 'docent_login_page.dart';
import 'privacy_policy_page.dart';
import 'selector_rol_page.dart';

enum ProfessorPublicActionKind {
  invitacio,
  acceptarSolicitud,
  rebutjarSolicitud,
}

class ProfessorPublicActionPage extends StatefulWidget {
  const ProfessorPublicActionPage({
    super.key,
    required this.kind,
    required this.token,
  });

  final ProfessorPublicActionKind kind;
  final String token;

  @override
  State<ProfessorPublicActionPage> createState() =>
      _ProfessorPublicActionPageState();
}

class _ProfessorPublicActionPageState extends State<ProfessorPublicActionPage> {
  final _service = InstitucionalOdooService();

  bool _processing = false;
  _ActionStatus _status = _ActionStatus.ready;
  String _message = '';

  bool get _isInvitation => widget.kind == ProfessorPublicActionKind.invitacio;
  bool get _isReject =>
      widget.kind == ProfessorPublicActionKind.rebutjarSolicitud;

  String get _title {
    switch (widget.kind) {
      case ProfessorPublicActionKind.invitacio:
        return 'Invitació docent';
      case ProfessorPublicActionKind.acceptarSolicitud:
        return 'Acceptar sol·licitud';
      case ProfessorPublicActionKind.rebutjarSolicitud:
        return 'Rebutjar sol·licitud';
    }
  }

  String get _subtitle {
    switch (widget.kind) {
      case ProfessorPublicActionKind.invitacio:
        return 'Accés segur per unir-te al centre en Joc Lector.';
      case ProfessorPublicActionKind.acceptarSolicitud:
        return 'Confirma que vols autoritzar este professorat al centre.';
      case ProfessorPublicActionKind.rebutjarSolicitud:
        return 'Confirma que vols rebutjar esta sol·licitud d’accés.';
    }
  }

  String get _readyTitle {
    switch (widget.kind) {
      case ProfessorPublicActionKind.invitacio:
        return 'Acceptar invitació';
      case ProfessorPublicActionKind.acceptarSolicitud:
        return 'Acceptar accés docent';
      case ProfessorPublicActionKind.rebutjarSolicitud:
        return 'Rebutjar accés docent';
    }
  }

  String get _successTitle {
    switch (widget.kind) {
      case ProfessorPublicActionKind.invitacio:
        return 'Invitació acceptada';
      case ProfessorPublicActionKind.acceptarSolicitud:
        return 'Sol·licitud acceptada';
      case ProfessorPublicActionKind.rebutjarSolicitud:
        return 'Sol·licitud rebutjada';
    }
  }

  IconData get _icon {
    if (_status == _ActionStatus.success) {
      return Icons.mark_email_read_rounded;
    }

    if (_status == _ActionStatus.error) {
      return Icons.error_outline_rounded;
    }

    return _isReject ? Icons.person_remove_rounded : Icons.person_add_rounded;
  }

  Color get _statusColor {
    if (_status == _ActionStatus.error) {
      return Colors.red.shade700;
    }

    return const Color(0xFF3F7D58);
  }

  Future<void> _executar() async {
    final token = widget.token.trim();

    if (token.isEmpty) {
      setState(() {
        _status = _ActionStatus.error;
        _message = 'L’enllaç no inclou cap token vàlid.';
      });
      return;
    }

    setState(() {
      _processing = true;
      _message = '';
    });

    try {
      if (_isInvitation) {
        final result = await _service.acceptarInvitacioProfessor(
          tokenInvitacio: token,
        );

        if (!mounted) return;

        setState(() {
          _status = result.status == ProfessorInvitationStatus.accepted
              ? _ActionStatus.success
              : _ActionStatus.error;
          _message = result.message;
        });
      } else if (_isReject) {
        final data = await _service.rebutjarSolicitudProfessorAmbToken(
          tokenTemporal: token,
        );

        if (!mounted) return;

        setState(() {
          _status = _ActionStatus.success;
          _message = _readMessage(data, fallback: 'Sol·licitud rebutjada.');
        });
      } else {
        final data = await _service.acceptarSolicitudProfessorAmbToken(
          tokenTemporal: token,
        );

        if (!mounted) return;

        setState(() {
          _status = _ActionStatus.success;
          _message = _readMessage(
            data,
            fallback: 'Professorat acceptat correctament.',
          );
        });
      }
    } on ApiClientException catch (error) {
      if (!mounted) return;

      setState(() {
        _status = _ActionStatus.error;
        _message = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _status = _ActionStatus.error;
        _message = 'No s’ha pogut completar l’acció.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _processing = false;
        });
      }
    }
  }

  static String _readMessage(
    Map<String, dynamic> data, {
    required String fallback,
  }) {
    final message = data['message'] ?? data['missatge'];

    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }

    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.authentication,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.appName),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SelectorRolPage()),
              );
            },
            child: const Text('Inici'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
              );
            },
            child: const Text('Privacitat'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(28),
              shrinkWrap: true,
              children: [
                Icon(_icon, size: 92, color: _statusColor),
                const SizedBox(height: 24),
                Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0E442E),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusPill(
                          text: _status == _ActionStatus.success
                              ? 'Tot correcte'
                              : _status == _ActionStatus.error
                              ? 'Cal revisar'
                              : 'Pendent de confirmació',
                          color: _statusColor,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _status == _ActionStatus.success
                              ? _successTitle
                              : _readyTitle,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _message.isEmpty
                              ? 'Revisa l’acció i confirma per continuar.'
                              : _message,
                        ),
                        if (_status == _ActionStatus.success &&
                            _isInvitation) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Ja pots tornar a l’app o iniciar sessió quan tingues les credencials corresponents.',
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (_status != _ActionStatus.success)
                          FilledButton.icon(
                            onPressed: _processing ? null : _executar,
                            icon: _processing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    _isReject
                                        ? Icons.close_rounded
                                        : Icons.check_rounded,
                                  ),
                            label: Text(
                              _processing ? 'Processant...' : _readyTitle,
                            ),
                          )
                        else
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => const DocentLoginPage(),
                                ),
                                (route) => false,
                              );
                            },
                            icon: const Icon(Icons.login_rounded),
                            label: const Text('Entrar com a docent'),
                          ),
                      ],
                    ),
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

enum _ActionStatus { ready, success, error }

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
