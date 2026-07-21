import 'package:flutter/material.dart';

import '../models/delegated_student_session.dart';
import '../models/effective_student_session.dart';
import '../services/delegated_student_service.dart';
import '../services/llibres_storage_service.dart';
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
            Material(
              color: const Color(0xFFFFE7A3),
              elevation: 3,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    children: [
                      const Icon(Icons.support_agent_rounded),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Assistència docent activa',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Estàs utilitzant Joc Lector en l’espai de '
                              '${widget.session.studentName}. Els canvis quedaran '
                              'registrats amb la teua identitat docent.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _closing ? null : _exit,
                        child: const Text('Eixir de l’espai lector'),
                      ),
                    ],
                  ),
                ),
              ),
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
