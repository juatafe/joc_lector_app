import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../models/notificacio_lectora.dart';
import '../services/cataleg_llibres_service.dart';
import '../services/notificacions_service.dart';
import '../services/review_privacy_service.dart';
import '../services/seguiment_llibres_service.dart';
import 'vincular_llibre_cataleg_page.dart';

class ValidacioDocentPage extends StatefulWidget {
  const ValidacioDocentPage({super.key, required this.llibres});

  final List<Llibre> llibres;

  @override
  State<ValidacioDocentPage> createState() => _ValidacioDocentPageState();
}

class _ValidacioDocentPageState extends State<ValidacioDocentPage> {
  late final List<Llibre> _llibres;

  @override
  void initState() {
    super.initState();
    _llibres = List<Llibre>.from(widget.llibres);
  }

  void _tornar() {
    Navigator.of(context).pop(_llibres);
  }

  Future<void> _obrirDetall(int index) async {
    final llibreActualitzat = await Navigator.of(context).push<Llibre>(
      MaterialPageRoute(
        builder: (_) => DetallValidacioDocentPage(llibre: _llibres[index]),
      ),
    );

    if (llibreActualitzat == null) {
      return;
    }

    setState(() {
      _llibres[index] = llibreActualitzat;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendents = _llibres
        .where((llibre) => llibre.validacio == LlibreValidacio.pendent)
        .length;

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.revisioDocent),
        backgroundColor: const Color(0xFFF7F3E8),
        leading: IconButton(
          onPressed: _tornar,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.school_rounded,
                size: 80,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 16),
              Text(
                AppTexts.validacioLectures,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${AppTexts.lecturesPendents} $pendents',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _llibres.isEmpty
                    ? const Center(child: Text(AppTexts.senseLlibres))
                    : ListView.builder(
                        itemCount: _llibres.length,
                        itemBuilder: (context, index) {
                          final llibre = _llibres[index];

                          return Card(
                            child: ListTile(
                              leading: Icon(
                                _iconaValidacio(llibre.validacio),
                                color: _colorValidacio(llibre.validacio),
                              ),
                              title: Text(llibre.titol),
                              subtitle: Text(
                                '${llibre.alumneId.isEmpty ? 'Codi de lectura sense identificar' : '${llibre.alumneId} · ${llibre.alumneEtiqueta}'}\n'
                                '${llibre.autor} · ${llibre.pagines} pàgines\n'
                                '${LlibreEstat.label(llibre.estat)} · ${LlibreValidacio.label(llibre.validacio)}',
                              ),
                              isThreeLine: true,
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => _obrirDetall(index),
                            ),
                          );
                        },
                      ),
              ),
              FilledButton.icon(
                onPressed: _tornar,
                icon: const Icon(Icons.save_rounded),
                label: const Text(AppTexts.guardarRevisio),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconaValidacio(String validacio) {
    switch (validacio) {
      case LlibreValidacio.validat:
        return Icons.verified_rounded;
      case LlibreValidacio.calAmpliar:
        return Icons.edit_note_rounded;
      case LlibreValidacio.noValidat:
        return Icons.cancel_rounded;
      case LlibreValidacio.pendent:
        return Icons.hourglass_top_rounded;
      case LlibreValidacio.noEnviat:
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }

  Color _colorValidacio(String validacio) {
    switch (validacio) {
      case LlibreValidacio.validat:
        return const Color(0xFF3F7D58);
      case LlibreValidacio.calAmpliar:
        return Colors.orange.shade800;
      case LlibreValidacio.noValidat:
        return Colors.red.shade700;
      case LlibreValidacio.pendent:
        return Colors.blueGrey.shade700;
      case LlibreValidacio.noEnviat:
      default:
        return Colors.grey.shade700;
    }
  }
}

class DetallValidacioDocentPage extends StatefulWidget {
  const DetallValidacioDocentPage({super.key, required this.llibre});

  final Llibre llibre;

  @override
  State<DetallValidacioDocentPage> createState() =>
      _DetallValidacioDocentPageState();
}

class _DetallValidacioDocentPageState extends State<DetallValidacioDocentPage> {
  late final TextEditingController _comentariController;
  late Llibre _llibre;
  LlibreCataleg? _llibreCataleg;

  @override
  void initState() {
    super.initState();
    _llibre = widget.llibre;
    _comentariController = TextEditingController(
      text: _llibre.comentariProfessor,
    );
    _carregarLlibreCataleg();
  }

  @override
  void dispose() {
    _comentariController.dispose();
    super.dispose();
  }

  Future<void> _carregarLlibreCataleg() async {
    if (_llibre.llibreId.isEmpty) {
      if (!mounted) {
        return;
      }

      setState(() {
        _llibreCataleg = null;
      });
      return;
    }

    final cataleg = await CatalegLlibresService.carregarCataleg();
    final index = cataleg.indexWhere((item) => item.id == _llibre.llibreId);

    if (!mounted) {
      return;
    }

    setState(() {
      _llibreCataleg = index == -1 ? null : cataleg[index];
    });
  }

  Future<void> _vincularCataleg() async {
    final lecturaActualitzada = await Navigator.of(context).push<Llibre>(
      MaterialPageRoute(
        builder: (_) => VincularLlibreCatalegPage(lectura: _llibre),
      ),
    );

    if (lecturaActualitzada == null) {
      return;
    }

    setState(() {
      _llibre = lecturaActualitzada;
    });

    await _carregarLlibreCataleg();
  }

  Future<void> _guardarAmbValidacio(String validacio) async {
    var llibreActualitzat = _llibre.copyWith(
      validacio: validacio,
      comentariProfessor: _comentariController.text.trim(),
      dataActualitzacio: DateTime.now().toIso8601String(),
    );

    final fitxaCataleg = await CatalegLlibresService.obtenirOCrearDesDeLectura(
      llibreActualitzat,
    );

    llibreActualitzat = llibreActualitzat.copyWith(
      llibreId: fitxaCataleg.id,
      titol: fitxaCataleg.titol,
      autor: fitxaCataleg.autor,
      pagines: fitxaCataleg.pagines,
      isbn: fitxaCataleg.isbn,
      editorial: fitxaCataleg.editorial,
      portadaUrl: fitxaCataleg.portadaUrl,
      portadaLocalPath: fitxaCataleg.portadaLocalPath,
    );

    if (validacio == LlibreValidacio.validat) {
      await CatalegLlibresService.incorporarRessenyaValidada(llibreActualitzat);

      if (llibreActualitzat.llibreId.isNotEmpty) {
        final seguit = await SeguimentLlibresService.estaSeguit(
          llibreActualitzat.llibreId,
        );

        if (seguit) {
          await NotificacionsService.afegirNotificacio(
            NotificacioLectora(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              tipus: NotificacioLectoraTipus.novaRessenya,
              titol: AppTexts.novaRessenyaRevisada,
              missatge:
                  'S’ha revisat una nova ressenya de “${llibreActualitzat.titol}”.',
              llibreId: llibreActualitzat.llibreId,
              dataCreacio: DateTime.now().toIso8601String(),
            ),
          );
        }
      }
    }

    if (!mounted) return;

    Navigator.of(context).pop(llibreActualitzat);
  }

  Future<void> _acceptarLectura() async {
    if (_llibre.visiblePublicament && _llibre.ressenya.trim().isNotEmpty) {
      final findings = ReviewPrivacyService.detect(_llibre.ressenya);
      if (findings.isNotEmpty) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cal revisar la ressenya'),
            content: Text(
              'La detecció preventiva ha trobat ${findings.join(', ')}. '
              'No es pot publicar fins que el docent revise i corregisca el text. '
              'Este avís automàtic no garantix l’anonimat.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Entés'),
              ),
            ],
          ),
        );
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar publicació anònima'),
          content: const SingleChildScrollView(
            child: Text(
              'Abans de publicar, confirma que has revisat personalment que:\n\n'
              '• no apareix el nom de l’alumne;\n'
              '• no apareix el pseudònim lector;\n'
              '• no hi ha telèfons, correus o xarxes socials;\n'
              '• no identifica familiars, companys o docents;\n'
              '• no conté informació de salut, ubicació o altres dades personals;\n'
              '• el text és adequat per a una publicació pública.\n\n'
              'La detecció automàtica és només preventiva i no garantix l’anonimat.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel·lar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('He revisat el text'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await _guardarAmbValidacio(LlibreValidacio.validat);
  }

  Widget _blocEvidencia({
    required String pregunta,
    required String resposta,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF3F7D58)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pregunta,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(resposta.isEmpty ? AppTexts.senseResposta : resposta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final llibre = _llibre;
    final mostrarVincular =
        llibre.llibreId.trim().isEmpty ||
        (_llibreCataleg?.pendentRevisio ?? false);

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.validacioDetallTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              const Icon(
                Icons.fact_check_rounded,
                size: 80,
                color: Color(0xFF3F7D58),
              ),
              const SizedBox(height: 16),
              Text(
                llibre.titol,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${llibre.autor} · ${llibre.pagines} pàgines',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Estat actual: ${LlibreValidacio.label(llibre.validacio)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3F7D58),
                ),
              ),
              const SizedBox(height: 24),

              if (llibre.ressenya.isNotEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.rate_review_rounded),
                    title: const Text('Ressenya'),
                    subtitle: Text(
                      '${llibre.ressenya}\n\n'
                      '${llibre.visiblePublicament ? 'L’alumne/a permet mostrar-la públicament sense nom.' : 'No marcada per a publicació pública.'}',
                    ),
                    isThreeLine: true,
                  ),
                ),

              const SizedBox(height: 8),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ressenya visible públicament'),
                subtitle: const Text(
                  'Només s’hauria de mostrar sense nom ni dades personals.',
                ),
                value: llibre.visiblePublicament,
                onChanged: (value) {
                  setState(() {
                    _llibre = _llibre.copyWith(visiblePublicament: value);
                  });
                },
              ),

              const SizedBox(height: 8),

              _blocEvidencia(
                pregunta: llibre.evidenciaPreguntaResum,
                resposta: llibre.evidenciaResum,
                icon: Icons.subject_rounded,
              ),
              _blocEvidencia(
                pregunta: llibre.evidenciaPreguntaEscena,
                resposta: llibre.evidenciaEscena,
                icon: Icons.movie_filter_rounded,
              ),
              _blocEvidencia(
                pregunta: llibre.evidenciaPreguntaPersonatge,
                resposta: llibre.evidenciaPersonatge,
                icon: Icons.person_rounded,
              ),
              _blocEvidencia(
                pregunta: llibre.evidenciaPreguntaOpinio,
                resposta: llibre.evidenciaOpinio,
                icon: Icons.psychology_rounded,
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _comentariController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: AppTexts.comentariProfessor,
                  hintText: AppTexts.comentariHint,
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.comment_rounded),
                ),
              ),

              const SizedBox(height: 24),

              if (mostrarVincular)
                OutlinedButton.icon(
                  onPressed: _vincularCataleg,
                  icon: const Icon(Icons.link_rounded),
                  label: const Text(AppTexts.catalegVincular),
                ),

              if (mostrarVincular) const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: _acceptarLectura,
                icon: const Icon(Icons.verified_rounded),
                label: const Text(AppTexts.acceptarLectura),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () =>
                    _guardarAmbValidacio(LlibreValidacio.calAmpliar),
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text(AppTexts.demanarMesInfo),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () =>
                    _guardarAmbValidacio(LlibreValidacio.noValidat),
                icon: const Icon(Icons.cancel_rounded),
                label: const Text(AppTexts.noAcceptarEncara),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
