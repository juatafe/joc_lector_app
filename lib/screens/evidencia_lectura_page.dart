import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';

class EvidenciaLecturaPage extends StatefulWidget {
  const EvidenciaLecturaPage({super.key, required this.llibre});

  final Llibre llibre;

  @override
  State<EvidenciaLecturaPage> createState() => _EvidenciaLecturaPageState();
}

class _EvidenciaLecturaPageState extends State<EvidenciaLecturaPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _resumController;
  late final TextEditingController _escenaController;
  late final TextEditingController _personatgeController;
  late final TextEditingController _opinioController;

  late final String _preguntaResum;
  late final String _preguntaEscena;
  late final String _preguntaPersonatge;
  late final String _preguntaOpinio;

  static const _preguntesResum = [
    'Resumeix el llibre en 3 o 4 frases, sense copiar la sinopsi.',
    'Explica quin és el conflicte principal del llibre.',
    'Conta de què va el llibre com si li ho explicares a un company.',
    'Què passa al principi i què canvia al llarg de la lectura?',
  ];

  static const _preguntesEscena = [
    'Conta una escena concreta que recordes i explica per què.',
    'Quin moment del llibre t’ha sorprés més?',
    'Quina part se t’ha fet més intensa, divertida o pesada?',
    'Descriu una escena que no sol aparéixer en una sinopsi.',
  ];

  static const _preguntesPersonatge = [
    'Quin personatge t’ha interessat més i per què?',
    'Quina decisió d’un personatge no comparteixes?',
    'Quin personatge canviaria més si la història continuara?',
    'Quin personatge llevaries de la història i què canviaria?',
  ];

  static const _preguntesOpinio = [
    'A qui recomanaries este llibre i per què?',
    'Què has aprés o què t’ha fet pensar este llibre?',
    'Per què li has posat esta valoració?',
    'Què canviaries del llibre si pogueres parlar amb l’autor o autora?',
  ];

  @override
  void initState() {
    super.initState();

    _preguntaResum = widget.llibre.evidenciaPreguntaResum.isNotEmpty
        ? widget.llibre.evidenciaPreguntaResum
        : _triaPregunta(_preguntesResum, 0);

    _preguntaEscena = widget.llibre.evidenciaPreguntaEscena.isNotEmpty
        ? widget.llibre.evidenciaPreguntaEscena
        : _triaPregunta(_preguntesEscena, 1);

    _preguntaPersonatge = widget.llibre.evidenciaPreguntaPersonatge.isNotEmpty
        ? widget.llibre.evidenciaPreguntaPersonatge
        : _triaPregunta(_preguntesPersonatge, 2);

    _preguntaOpinio = widget.llibre.evidenciaPreguntaOpinio.isNotEmpty
        ? widget.llibre.evidenciaPreguntaOpinio
        : _triaPregunta(_preguntesOpinio, 3);

    _resumController = TextEditingController(
      text: widget.llibre.evidenciaResum,
    );

    _escenaController = TextEditingController(
      text: widget.llibre.evidenciaEscena,
    );

    _personatgeController = TextEditingController(
      text: widget.llibre.evidenciaPersonatge,
    );

    _opinioController = TextEditingController(
      text: widget.llibre.evidenciaOpinio,
    );
  }

  @override
  void dispose() {
    _resumController.dispose();
    _escenaController.dispose();
    _personatgeController.dispose();
    _opinioController.dispose();
    super.dispose();
  }

  String _triaPregunta(List<String> preguntes, int offset) {
    final textBase = '${widget.llibre.titol}${widget.llibre.autor}';
    final seed = textBase.codeUnits.fold<int>(
      0,
      (total, value) => total + value,
    );

    final index = (seed + offset) % preguntes.length;

    return preguntes[index];
  }

  String? _validaResposta(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Cal respondre esta pregunta.';
    }

    if (text.length < 20) {
      return 'Dona un poc més de detall. Amb quatre paraules no enganyem ni al gat.';
    }

    return null;
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final llibreActualitzat = widget.llibre.copyWith(
      evidenciaPreguntaResum: _preguntaResum,
      evidenciaResum: _resumController.text.trim(),
      evidenciaPreguntaEscena: _preguntaEscena,
      evidenciaEscena: _escenaController.text.trim(),
      evidenciaPreguntaPersonatge: _preguntaPersonatge,
      evidenciaPersonatge: _personatgeController.text.trim(),
      evidenciaPreguntaOpinio: _preguntaOpinio,
      evidenciaOpinio: _opinioController.text.trim(),
      validacio: LlibreValidacio.pendent,
      comentariProfessor: '',
    );

    Navigator.of(context).pop(llibreActualitzat);
  }

  Widget _campPregunta({
    required String pregunta,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      minLines: 3,
      maxLines: 5,
      validator: _validaResposta,
      decoration: InputDecoration(
        labelText: pregunta,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      contentType: AppContentType.form,
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text(AppTexts.evidenciaTitle),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const Icon(
                  Icons.fact_check_rounded,
                  size: 80,
                  color: Color(0xFF3F7D58),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.llibre.titol,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppTexts.evidenciaSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                _campPregunta(
                  pregunta: _preguntaResum,
                  controller: _resumController,
                  icon: Icons.subject_rounded,
                ),
                const SizedBox(height: 16),
                _campPregunta(
                  pregunta: _preguntaEscena,
                  controller: _escenaController,
                  icon: Icons.movie_filter_rounded,
                ),
                const SizedBox(height: 16),
                _campPregunta(
                  pregunta: _preguntaPersonatge,
                  controller: _personatgeController,
                  icon: Icons.person_rounded,
                ),
                const SizedBox(height: 16),
                _campPregunta(
                  pregunta: _preguntaOpinio,
                  controller: _opinioController,
                  icon: Icons.psychology_rounded,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _guardar,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text(AppTexts.enviarEvidencia),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
