import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/classe_lectora.dart';

class ProfessorAlumnesPage extends StatelessWidget {
  const ProfessorAlumnesPage({
    super.key,
    required this.classe,
  });

  final ClasseLectora classe;

  Future<void> _copiarCodi(
    BuildContext context,
    AlumneClasse alumne,
  ) async {
    await Clipboard.setData(
      ClipboardData(text: alumne.codiAcces),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Codi copiat: ${alumne.codiAcces}'),
      ),
    );
  }

  Future<void> _copiarTots(BuildContext context) async {
    final text = classe.alumnes.map((alumne) {
      final ordre = alumne.ordre.toString().padLeft(2, '0');

      return '$ordre · ${alumne.idLlista} · ${alumne.etiqueta} · ${alumne.codiAcces}';
    }).join('\n');

    await Clipboard.setData(
      ClipboardData(text: text),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Llistat de codis copiat. Ara ja pots fer de repartidor oficial.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alumnes = classe.alumnes;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Codis de l\'alumnat'),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: alumnes.isEmpty ? null : () => _copiarTots(context),
            icon: const Icon(Icons.copy_all_rounded),
            tooltip: 'Copiar tots els codis',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.badge_rounded,
                size: 80,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 16),
              Text(
                classe.nom,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '${classe.curs} · ${alumnes.length} alumnes',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_rounded),
                  title: const Text('Reparteix un codi per ordre de llista'),
                  subtitle: const Text(
                    'El professorat sap qui és id01, id02, id03... L\'app no necessita guardar noms reals.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: alumnes.isEmpty
                    ? const Center(
                        child: Text(
                          'Esta classe no té codis generats.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: alumnes.length,
                        itemBuilder: (context, index) {
                          final alumne = alumnes[index];
                          final ordre = alumne.ordre.toString().padLeft(2, '0');

                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF3F7D58),
                                foregroundColor: Colors.white,
                                child: Text(ordre),
                              ),
                              title: Text('${alumne.idLlista} · ${alumne.etiqueta}'),
                              subtitle: Text(
                                alumne.codiAcces,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.copy_rounded),
                                onPressed: () => _copiarCodi(context, alumne),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
