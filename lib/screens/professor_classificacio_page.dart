import 'package:flutter/material.dart';

import '../services/odoo_api_service.dart';
import '../widgets/responsive_layout.dart';

class ProfessorClassificacioPage extends StatefulWidget {
  const ProfessorClassificacioPage({super.key, required this.codiClasse});

  final String codiClasse;

  @override
  State<ProfessorClassificacioPage> createState() =>
      _ProfessorClassificacioPageState();
}

class _ProfessorClassificacioPageState
    extends State<ProfessorClassificacioPage> {
  bool _loading = true;
  String _error = '';
  List<Map<String, dynamic>> _ranking = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final data = await OdooApiService().carregarClassificacioProfessor(
        codiClasse: widget.codiClasse,
      );
      final raw = data['ranking'] is List ? data['ranking'] as List : const [];
      if (!mounted) return;
      setState(() {
        _ranking = raw
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  Future<void> _showHistory(Map<String, dynamic> student) async {
    final data = await OdooApiService().carregarClassificacioProfessor(
      codiClasse: widget.codiClasse,
      studentId: '${student['student_id'] ?? ''}',
    );
    if (!mounted) return;
    final raw = data['points_history'] is List
        ? data['points_history'] as List
        : const [];
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Historial de punts · ${student['reader_alias'] ?? ''}'),
        content: ResponsiveDialogBody(
          list: true,
          child: raw.isEmpty
              ? const Text('Encara no hi ha moviments de punts.')
              : ListView(
                  shrinkWrap: true,
                  children: raw.whereType<Map>().map((movement) {
                    final points = movement['points'] ?? 0;
                    return ListTile(
                      leading: Icon(
                        points is num && points < 0
                            ? Icons.remove_circle_outline
                            : Icons.add_circle_outline,
                      ),
                      title: Text('${movement['reason'] ?? movement['type']}'),
                      subtitle: Text('${movement['date'] ?? ''}'),
                      trailing: Text(
                        '${points is num && points > 0 ? '+' : ''}$points',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tancar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      appBar: AppBar(
        title: const Text('Classificació lectora'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualitzar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(child: Text('No s’ha pogut carregar.\n$_error'))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Text(
                  'Punts i posicions de la classe',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ..._ranking.map(
                  (student) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${student['position'] ?? 0}'),
                      ),
                      title: Text('${student['reader_alias'] ?? ''}'),
                      subtitle: Text(
                        '${student['total_points'] ?? 0} punts · '
                        '${student['validated_books'] ?? 0} lectures · '
                        '${student['validated_pages'] ?? 0} pàgines · '
                        '${student['completed_challenges'] ?? 0} reptes\n'
                        'Lectures: ${student['reading_points'] ?? 0} · '
                        'Bonificacions: ${student['challenge_points'] ?? 0} · '
                        'Ajustos: ${student['adjustment_points'] ?? 0}',
                      ),
                      isThreeLine: true,
                      onTap: () => _showHistory(student),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
