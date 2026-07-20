import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/classe_lectora.dart';
import '../services/classes_storage_service.dart';
import '../services/docent_auth_service.dart';

class ProfessorAlumnesPage extends StatefulWidget {
  const ProfessorAlumnesPage({super.key, required this.classe});

  final ClasseLectora classe;

  @override
  State<ProfessorAlumnesPage> createState() => _ProfessorAlumnesPageState();
}

class _ProfessorAlumnesPageState extends State<ProfessorAlumnesPage> {
  late ClasseLectora _classe;
  bool _carregant = false;

  @override
  void initState() {
    super.initState();
    _classe = widget.classe;
    if (_classe.alumnes.isEmpty &&
        (_classe.serverId.isNotEmpty || _classe.codi.isNotEmpty)) {
      _carregarAlumnesServidor();
    }
  }

  Future<void> _carregarAlumnesServidor() async {
    if (!mounted) return;
    setState(() => _carregant = true);

    final alumnes = await DocentAuthService().carregarAlumnesClasse(
      classeId: _classe.serverId,
      codiClasse: _classe.codi,
    );

    if (!mounted) return;
    setState(() {
      _carregant = false;
      if (alumnes.isNotEmpty) {
        _classe = _classe.copyWith(alumnes: alumnes);
      }
    });

    if (alumnes.isNotEmpty) {
      await ClassesStorageService.actualitzarClasse(_classe);
    }
  }

  Future<void> _copiarCodi(BuildContext context, AlumneClasse alumne) async {
    await Clipboard.setData(ClipboardData(text: alumne.codiAcces));

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Codi copiat: ${alumne.codiAcces}')));
  }

  Future<void> _copiarTots(BuildContext context) async {
    final text = _classe.alumnes
        .map((alumne) {
          final ordre = alumne.ordre.toString().padLeft(2, '0');

          return '$ordre · ${alumne.usuariApp} · ${alumne.etiqueta} · ${alumne.codiAcces}';
        })
        .join('\n');

    await Clipboard.setData(ClipboardData(text: text));

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Llistat de codis copiat.')));
  }

  String _htmlEscape(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
  }

  Future<void> _copiarEtiquetes(BuildContext context) async {
    final etiquetes = _classe.alumnes
        .map((alumne) {
          final ordre = alumne.ordre.toString().padLeft(2, '0');

          return '''
<div class="etiqueta">
  <div class="classe">${_htmlEscape(_classe.nom)}</div>
  <div><strong>Usuari:</strong> ${_htmlEscape(alumne.usuariApp)}</div>
  <div><strong>Codi:</strong> ${_htmlEscape(alumne.codiAcces)}</div>
  <div class="ordre">#${_htmlEscape(ordre)}</div>
</div>''';
        })
        .join('\n');

    final html =
        '''
<!doctype html>
<html lang="ca">
<head>
  <meta charset="utf-8">
  <style>
    @page { margin: 8mm; }
    body {
      font-family: Arial, sans-serif;
      margin: 0;
      color: #123D2A;
    }
    .full {
      display: flex;
      flex-wrap: wrap;
      gap: 2mm;
    }
    .etiqueta {
      box-sizing: border-box;
      width: 60mm;
      height: 20mm;
      border: 0.25mm dashed #2F7D4F;
      border-radius: 1.5mm;
      padding: 2mm 2.5mm;
      overflow: hidden;
      font-size: 8.5pt;
      line-height: 1.2;
      break-inside: avoid;
      position: relative;
    }
    .classe {
      font-weight: 700;
      font-size: 9pt;
      margin-bottom: 1mm;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .ordre {
      position: absolute;
      right: 2mm;
      bottom: 1.5mm;
      font-size: 7pt;
      color: #6B756E;
    }
  </style>
</head>
<body>
  <div class="full">
$etiquetes
  </div>
</body>
</html>''';

    await Clipboard.setData(ClipboardData(text: html));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Etiquetes 60x20 copiades en HTML.')),
    );
  }

  void _mostrarCredencial(BuildContext context, AlumneClasse alumne) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _CredencialAlumnePage(classe: _classe, alumne: alumne),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alumnes = _classe.alumnes;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Codis de l\'alumnat'),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: alumnes.isEmpty ? null : () => _copiarEtiquetes(context),
            icon: const Icon(Icons.sell_rounded),
            tooltip: 'Copiar etiquetes 60x20',
          ),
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
                _classe.nom,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_classe.curs} · ${_classe.totalAlumnes} alumnes',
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
                child: _carregant
                    ? const Center(child: CircularProgressIndicator())
                    : alumnes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Esta classe encara no té codis disponibles en Joc Lector.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _carregarAlumnesServidor,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Tornar a carregar'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: alumnes.length,
                        itemBuilder: (context, index) {
                          final alumne = alumnes[index];
                          final ordre = alumne.ordre.toString().padLeft(2, '0');

                          return Card(
                            child: ListTile(
                              onTap: () => _mostrarCredencial(context, alumne),
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF3F7D58),
                                foregroundColor: Colors.white,
                                child: Text(ordre),
                              ),
                              title: Text(alumne.usuariApp),
                              subtitle: Text(
                                '${alumne.etiqueta}\n${alumne.codiAcces}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: const Icon(Icons.copy_rounded),
                                onPressed: () => _copiarCodi(context, alumne),
                                tooltip: 'Copiar codi',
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

class _CredencialAlumnePage extends StatelessWidget {
  const _CredencialAlumnePage({required this.classe, required this.alumne});

  final ClasseLectora classe;
  final AlumneClasse alumne;

  Future<void> _copiarCodi(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: alumne.codiAcces));

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Codi copiat: ${alumne.codiAcces}')));
  }

  String _qrUrl() {
    final base = Uri.base;
    final path = base.path.trim().isEmpty ? '/lectures/app/' : base.path;

    return base
        .replace(
          path: path,
          queryParameters: {
            'view': 'passaport',
            'usuari': alumne.usuariApp,
            'codi_classe': classe.codi,
            'codi_alumne': alumne.codiAcces,
          },
        )
        .toString();
  }

  @override
  Widget build(BuildContext context) {
    final ordre = alumne.ordre.toString().padLeft(2, '0');
    final qrUrl = _qrUrl();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Credencial de lectura'),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(
                Icons.badge_rounded,
                size: 84,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 18),
              Text(
                classe.nom,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                classe.curs,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 28),
              Card(
                color: Colors.white.withValues(alpha: 0.86),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '#$ordre',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: const Color(0xFF3F7D58),
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Usuari'),
                      Text(
                        alumne.usuariApp,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 22),
                      const Text('Codi'),
                      SelectableText(
                        alumne.codiAcces,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: const Color(0xFF123D2A),
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 22),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF2F7D4F)),
                          ),
                          child: QrImageView(
                            data: qrUrl,
                            version: QrVersions.auto,
                            size: 148,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Escaneja per entrar directament al passaport.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _copiarCodi(context),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copiar codi'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
