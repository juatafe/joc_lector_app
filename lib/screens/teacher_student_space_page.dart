import 'package:flutter/material.dart';

import '../models/delegated_student_session.dart';
import '../models/effective_student_session.dart';
import '../services/delegated_student_service.dart';
import '../services/llibres_storage_service.dart';
import '../widgets/responsive_layout.dart';
import 'passaport_page.dart';

class TeacherStudentSpacePage extends StatefulWidget {
  const TeacherStudentSpacePage({super.key, required this.session});

  final DelegatedStudentSession session;

  @override
  State<TeacherStudentSpacePage> createState() =>
      _TeacherStudentSpacePageState();
}

class _TeacherStudentSpacePageState extends State<TeacherStudentSpacePage> {
  final _service = const DelegatedStudentService();
  bool _closing = false;

  Future<void> _exit() async {
    if (_closing) return;
    setState(() => _closing = true);
    try {
      await _service.close(widget.session);
    } catch (_) {
      // Un token caducat ja no és reutilitzable.
    }
    await LlibresStorageService.eliminarLlibres(
      'delegated:${widget.session.studentId}',
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _exit();
      },
      child: Scaffold(
        body: Column(
          children: [
            TeacherAssistanceBanner(
              session: widget.session,
              closing: _closing,
              onExit: _exit,
            ),
            Expanded(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => PassaportPage(
                    codiClasse: widget.session.className,
                    alumneId: widget.session.studentId,
                    alumneEtiqueta: widget.session.studentName,
                    codiAcces: '',
                    delegatedToken: widget.session.token,
                    effectiveSession: EffectiveStudentSession.delegated(
                      widget.session,
                    ),
                    onExitDelegated: _exit,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TeacherAssistanceBanner extends StatelessWidget {
  const TeacherAssistanceBanner({
    super.key,
    required this.session,
    required this.closing,
    required this.onExit,
  });

  final DelegatedStudentSession session;
  final bool closing;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFE7A3),
      elevation: 3,
      child: SafeArea(
        bottom: false,
        child: AppContentContainer(
          verticalPadding: 10,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final text = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assistència docent activa',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Estàs utilitzant Joc Lector en l’espai de '
                    '${session.studentName}. Els canvis quedaran '
                    'registrats amb la teua identitat docent.',
                  ),
                ],
              );
              final action = TextButton(
                onPressed: closing ? null : onExit,
                child: const Text('Eixir de l’espai lector'),
              );
              if (constraints.maxWidth < ResponsiveBreakpoints.tablet) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.support_agent_rounded),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Assistència docent activa',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Espai de ${session.studentName}. Els canvis queden '
                      'registrats amb la teua identitat docent.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(alignment: Alignment.centerRight, child: action),
                  ],
                );
              }
              return Row(
                children: [
                  const Icon(Icons.support_agent_rounded),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: text),
                  const SizedBox(width: AppSpacing.sm),
                  action,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
