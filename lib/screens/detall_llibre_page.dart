import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../models/llibre.dart';
import 'evidencia_lectura_page.dart';

class DetallLlibrePage extends StatefulWidget {
  const DetallLlibrePage({super.key, required this.llibre});

  final Llibre llibre;

  @override
  State<DetallLlibrePage> createState() => _DetallLlibrePageState();
}

class _DetallLlibrePageState extends State<DetallLlibrePage> {
  late Llibre _llibreActual;

  late final TextEditingController _ressenyaController;
  late int _valoracio;
  late String _estat;
  late String _dataInici;
  late String _dataFi;
  late bool _visiblePublicament;

  @override
  void initState() {
    super.initState();

    _llibreActual = widget.llibre;

    _ressenyaController = TextEditingController(text: widget.llibre.ressenya);

    _valoracio = widget.llibre.valoracio;
    _estat = LlibreEstat.tots.contains(widget.llibre.estat)
        ? widget.llibre.estat
        : LlibreEstat.perLlegir;
    _dataInici = widget.llibre.dataInici;
    _dataFi = widget.llibre.dataFi.isNotEmpty
        ? widget.llibre.dataFi
        : widget.llibre.dataLectura;
    _visiblePublicament = widget.llibre.visiblePublicament;
  }

  @override
  void dispose() {
    _ressenyaController.dispose();
    super.dispose();
  }

  String _formatDateIso(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  void _canviarEstat(String? nouEstat) {
    if (nouEstat == null) {
      return;
    }

    setState(() {
      _estat = nouEstat;

      if ((_estat == LlibreEstat.llegint ||
              _estat == LlibreEstat.llegit ||
              _estat == LlibreEstat.abandonat) &&
          _dataInici.isEmpty) {
        _dataInici = _formatDateIso(DateTime.now());
      }

      if (_estat == LlibreEstat.llegit && _dataFi.isEmpty) {
        _dataFi = _formatDateIso(DateTime.now());
      }

      if (_estat != LlibreEstat.llegit) {
        _dataFi = '';
      }
    });
  }

  Future<void> _triarData({
    required String dataActual,
    required ValueChanged<String> onSelected,
  }) async {
    final initialDate = DateTime.tryParse(dataActual) ?? DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null) {
      return;
    }

    setState(() {
      onSelected(_formatDateIso(selectedDate));
    });
  }

  Llibre _crearLlibreAmbCanvis({String? validacio}) {
    return _llibreActual.copyWith(
      ressenya: _ressenyaController.text.trim(),
      valoracio: _valoracio,
      estat: _estat,
      dataInici: _dataInici,
      dataFi: _estat == LlibreEstat.llegit ? _dataFi : '',
      dataLectura: _estat == LlibreEstat.llegit ? _dataFi : '',
      validacio: validacio,
      visiblePublicament: _visiblePublicament,
    );
  }

  Future<void> _obrirEvidencia() async {
    if (_estat == LlibreEstat.llegit && _dataFi.isEmpty) {
      setState(() {
        _dataFi = _formatDateIso(DateTime.now());
      });
    }

    final llibreBase = _crearLlibreAmbCanvis();

    final llibreActualitzat = await Navigator.of(context).push<Llibre>(
      MaterialPageRoute(
        builder: (_) => EvidenciaLecturaPage(llibre: llibreBase),
      ),
    );

    if (llibreActualitzat == null) {
      return;
    }

    setState(() {
      _llibreActual = llibreActualitzat;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Evidència enviada. Ara queda pendent de validació.'),
      ),
    );
  }

  void _guardar() {
    if (_estat == LlibreEstat.llegit && _dataFi.isEmpty) {
      _dataFi = _formatDateIso(DateTime.now());
    }

    if ((_estat == LlibreEstat.llegint ||
            _estat == LlibreEstat.llegit ||
            _estat == LlibreEstat.abandonat) &&
        _dataInici.isEmpty) {
      _dataInici = _formatDateIso(DateTime.now());
    }

    if (_estat == LlibreEstat.llegit && !_llibreActual.teEvidenciaCompleta) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Per marcar-lo com a llegit, cal completar l’evidència de lectura.',
          ),
        ),
      );

      _obrirEvidencia();
      return;
    }

    final validacioFinal = _estat == LlibreEstat.llegit
        ? LlibreValidacio.pendent
        : LlibreValidacio.noEnviat;

    final llibreActualitzat = _crearLlibreAmbCanvis(validacio: validacioFinal);

    Navigator.of(context).pop(llibreActualitzat);
  }

  String get _estrelles {
    if (_valoracio == 0) {
      return 'Sense valorar encara';
    }

    return '★' * _valoracio + '☆' * (5 - _valoracio);
  }

  @override
  Widget build(BuildContext context) {
    final dataIniciVisible = _dataInici.isEmpty
        ? 'Sense data'
        : LlibreEstat.formatData(_dataInici);
    final dataFiVisible = _dataFi.isEmpty
        ? 'Sense data'
        : LlibreEstat.formatData(_dataFi);

    final evidenciaCompletada = _llibreActual.teEvidenciaCompleta;

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Detall del llibre'),
        backgroundColor: const Color(0xFFF7F3E8),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.book_rounded,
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
                '${widget.llibre.autor} · ${widget.llibre.pagines} pàgines',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _estat,
                decoration: const InputDecoration(
                  labelText: 'Estat de lectura',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag_rounded),
                ),
                items: LlibreEstat.tots.map((estat) {
                  return DropdownMenuItem(
                    value: estat,
                    child: Text(LlibreEstat.label(estat)),
                  );
                }).toList(),
                onChanged: _canviarEstat,
              ),
              if (_estat == LlibreEstat.llegint ||
                  _estat == LlibreEstat.llegit ||
                  _estat == LlibreEstat.abandonat) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _triarData(
                    dataActual: _dataInici,
                    onSelected: (data) => _dataInici = data,
                  ),
                  icon: const Icon(Icons.play_circle_rounded),
                  label: Text('Data d’inici: $dataIniciVisible'),
                ),
              ],
              if (_estat == LlibreEstat.llegit) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _triarData(
                    dataActual: _dataFi,
                    onSelected: (data) => _dataFi = data,
                  ),
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text('Data de fi: $dataFiVisible'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _obrirEvidencia,
                  icon: Icon(
                    evidenciaCompletada
                        ? Icons.check_circle_rounded
                        : Icons.fact_check_rounded,
                  ),
                  label: Text(
                    evidenciaCompletada
                        ? 'Evidència completada'
                        : 'Completar evidència de lectura',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Validació: ${LlibreValidacio.label(_llibreActual.validacio)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: evidenciaCompletada
                        ? const Color(0xFF3F7D58)
                        : Colors.orange.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Valoració',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _estrelles,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF3F7D58),
                ),
              ),
              Slider(
                value: _valoracio.toDouble(),
                min: 0,
                max: 5,
                divisions: 5,
                label: _valoracio == 0 ? 'Sense valorar' : '$_valoracio',
                onChanged: (value) {
                  setState(() {
                    _valoracio = value.toInt();
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextFormField(
                  controller: _ressenyaController,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: 'Ressenya',
                    hintText: 'Escriu què t’ha semblat el llibre...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.rate_review_rounded),
                  ),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Mostrar la ressenya si el professorat la valida',
                ),
                subtitle: const Text(
                  'Es publicarà sense el teu nom ni dades personals.',
                ),
                value: _visiblePublicament,
                onChanged: (value) {
                  setState(() {
                    _visiblePublicament = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Guardar canvis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
