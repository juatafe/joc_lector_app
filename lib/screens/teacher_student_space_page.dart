import 'package:flutter/material.dart';

import '../models/delegated_student_session.dart';
import '../services/delegated_student_service.dart';

class TeacherStudentSpacePage extends StatefulWidget {
  const TeacherStudentSpacePage({super.key, required this.session});

  final DelegatedStudentSession session;

  @override
  State<TeacherStudentSpacePage> createState() =>
      _TeacherStudentSpacePageState();
}

class _TeacherStudentSpacePageState extends State<TeacherStudentSpacePage> {
  final _service = const DelegatedStudentService();
  late DelegatedStudentSession _session;
  Map<String, dynamic>? _home;
  bool _loading = true;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _load();
  }

  Future<void> _load() async {
    try {
      final home = await _service.home(_session);
      if (!mounted) return;
      setState(() {
        _home = home;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La sessió d’assistència ha caducat.')),
      );
    }
  }

  Future<void> _enableAssistance() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Activar assistència'),
        content: const Text(
          'Les accions que realitzes quedaran registrades com a assistència docent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel·lar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Activar assistència'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final session = await _service.enableAssistance(_session);
      if (!mounted) return;
      setState(() => _session = session);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No s’ha pogut activar l’assistència.')),
      );
    }
  }

  Future<void> _exit() async {
    if (_closing) return;
    setState(() => _closing = true);
    try {
      await _service.close(_session);
    } catch (_) {
      // El context local s'elimina igualment: un token caducat ja no és usable.
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final passport = _home?['passport'] is Map
        ? Map<String, dynamic>.from(_home!['passport'] as Map)
        : <String, dynamic>{};
    final readings = _home?['readings'] is List
        ? _home!['readings'] as List
        : const [];
    final challenges = _home?['challenges'] is List
        ? _home!['challenges'] as List
        : const [];
    final assistance = _session.assistanceActive;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _exit();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Espai lector de l’alumne')),
        body: Column(
          children: [
            Material(
              color: assistance
                  ? const Color(0xFFFFE7A3)
                  : const Color(0xFFDCEFE2),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        assistance
                            ? Icons.support_agent_rounded
                            : Icons.visibility_rounded,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              assistance
                                  ? 'Assistència docent activa'
                                  : 'Mode de vista de l’alumne',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              assistance
                                  ? 'Els canvis quedaran registrats amb la teua identitat docent.'
                                  : 'Estàs visualitzant l’espai lector de ${_session.studentName}.',
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                if (!assistance)
                                  OutlinedButton(
                                    onPressed: _enableAssistance,
                                    child: const Text('Activar assistència'),
                                  ),
                                TextButton(
                                  onPressed: _closing ? null : _exit,
                                  child: const Text('Eixir de l’espai lector'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(18),
                        children: [
                          Text(
                            _session.studentName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(_session.className),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _Stat(
                                  label: 'Punts',
                                  value: '${passport['points'] ?? 0}',
                                ),
                              ),
                              Expanded(
                                child: _Stat(
                                  label: 'Nivell',
                                  value: '${passport['level'] ?? 1}',
                                ),
                              ),
                              Expanded(
                                child: _Stat(
                                  label: 'Lectures',
                                  value: '${readings.length}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Lectures',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (readings.isEmpty)
                            const ListTile(
                              title: Text('Encara no hi ha lectures.'),
                            )
                          else
                            ...readings.whereType<Map>().map((raw) {
                              final reading = Map<String, dynamic>.from(raw);
                              return Card(
                                child: ListTile(
                                  leading: const Icon(Icons.menu_book_rounded),
                                  title: Text(
                                    '${reading['titol'] ?? 'Llibre'}',
                                  ),
                                  subtitle: Text(
                                    '${reading['autor'] ?? ''}\n'
                                    'Estat: ${reading['estat_app'] ?? reading['estat'] ?? ''} · '
                                    'Validació: ${reading['estat_validacio'] ?? ''}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            }),
                          const SizedBox(height: 18),
                          Text(
                            'Reptes',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (challenges.isEmpty)
                            const ListTile(
                              title: Text('No hi ha reptes disponibles.'),
                            )
                          else
                            ...challenges.whereType<Map>().map((raw) {
                              final challenge = Map<String, dynamic>.from(raw);
                              return Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.emoji_events_rounded,
                                  ),
                                  title: Text(
                                    '${challenge['name'] ?? challenge['nom'] ?? 'Repte'}',
                                  ),
                                  subtitle: Text(
                                    'Estat: ${challenge['status'] ?? ''} · '
                                    '${challenge['bingo_cell_count'] ?? challenge['objectiu'] ?? 0} caselles',
                                  ),
                                ),
                              );
                            }),
                          if (assistance)
                            const Card(
                              child: ListTile(
                                leading: Icon(Icons.info_outline_rounded),
                                title: Text(
                                  'Les validacions i els punts continuen gestionant-se des de les pantalles docents.',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label),
          ],
        ),
      ),
    );
  }
}
