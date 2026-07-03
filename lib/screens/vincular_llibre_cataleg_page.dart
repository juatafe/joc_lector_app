import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/llibre.dart';
import '../models/llibre_cataleg.dart';
import '../services/cataleg_llibres_service.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';

class VincularLlibreCatalegPage extends StatefulWidget {
  const VincularLlibreCatalegPage({super.key, this.lectura, this.llibreOrigen})
    : assert(lectura != null || llibreOrigen != null);

  final Llibre? lectura;
  final LlibreCataleg? llibreOrigen;

  @override
  State<VincularLlibreCatalegPage> createState() =>
      _VincularLlibreCatalegPageState();
}

class _VincularLlibreCatalegPageState extends State<VincularLlibreCatalegPage> {
  final _cercaController = TextEditingController();

  LlibreCataleg? _origen;
  bool _carregant = true;
  bool _vinculant = false;
  List<LlibreCataleg> _resultats = [];

  @override
  void initState() {
    super.initState();
    _carregarOrigen();
  }

  @override
  void dispose() {
    _cercaController.dispose();
    super.dispose();
  }

  Future<void> _carregarOrigen() async {
    if (widget.llibreOrigen != null) {
      setState(() {
        _origen = widget.llibreOrigen;
        _carregant = false;
      });
      return;
    }

    final lectura = widget.lectura;

    if (lectura == null) {
      setState(() {
        _carregant = false;
      });
      return;
    }

    LlibreCataleg? origen;
    final cataleg = await CatalegLlibresService.carregarCataleg();

    if (lectura.llibreId.isNotEmpty) {
      final index = cataleg.indexWhere((item) => item.id == lectura.llibreId);

      if (index != -1) {
        origen = cataleg[index];
      }
    }

    if (origen == null && lectura.isbn.trim().isNotEmpty) {
      final isbnNet = CatalegLlibresService.normalitzarText(lectura.isbn);
      final index = cataleg.indexWhere(
        (item) => CatalegLlibresService.normalitzarText(item.isbn) == isbnNet,
      );

      if (index != -1) {
        origen = cataleg[index];
      }
    }

    if (origen == null) {
      final titol = CatalegLlibresService.normalitzarText(lectura.titol);
      final autor = CatalegLlibresService.normalitzarText(lectura.autor);
      final index = cataleg.indexWhere(
        (item) =>
            CatalegLlibresService.normalitzarText(item.titol) == titol &&
            CatalegLlibresService.normalitzarText(item.autor) == autor,
      );

      if (index != -1) {
        origen = cataleg[index];
      }
    }

    origen ??= LlibreCataleg(
      id: lectura.llibreId,
      titol: lectura.titol,
      autor: lectura.autor,
      pagines: lectura.pagines,
      isbn: lectura.isbn,
      editorial: lectura.editorial,
      portadaUrl: lectura.portadaUrl,
      portadaLocalPath: lectura.portadaLocalPath,
      pendentRevisio: true,
      creatPer: 'alumne',
      dataCreacio: lectura.dataAfegit,
      dataActualitzacio: lectura.dataActualitzacio,
      actiu: true,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _origen = origen;
      _carregant = false;
    });
  }

  Future<void> _buscar(String text) async {
    final origen = _origen;

    if (origen == null) {
      return;
    }

    final resultats = await CatalegLlibresService.buscar(text);

    if (!mounted) {
      return;
    }

    setState(() {
      _resultats = resultats.where((item) => item.id != origen.id).toList();
    });
  }

  Future<void> _vincularAmb(LlibreCataleg desti) async {
    final origen = _origen;

    if (origen == null) {
      return;
    }

    setState(() {
      _vinculant = true;
    });

    await CatalegLlibresService.substituirLlibreEnLectures(
      origen: origen,
      desti: desti,
    );

    if (origen.id.isNotEmpty && origen.id != desti.id) {
      await CatalegLlibresService.fusionarLlibres(
        llibreOrigenId: origen.id,
        llibreDestiId: desti.id,
      );
    }

    final lecturaActualitzada = widget.lectura?.copyWith(
      llibreId: desti.id,
      titol: desti.titol,
      autor: desti.autor,
      pagines: desti.pagines,
      isbn: desti.isbn,
      editorial: desti.editorial,
      portadaUrl: desti.portadaUrl,
      portadaLocalPath: desti.portadaLocalPath,
      dataActualitzacio: DateTime.now().toIso8601String(),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.catalegLecturesVinculades)),
    );

    Navigator.of(context).pop(lecturaActualitzada);
  }

  @override
  Widget build(BuildContext context) {
    final origen = _origen;

    return JocPage(
      title: AppTexts.catalegVincular,
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                const JocHeader(
                  icon: Icons.link_rounded,
                  title: AppTexts.catalegVincular,
                  subtitle: AppTexts.catalegTitle,
                  compact: true,
                ),
                const SizedBox(height: 12),
                if (origen != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.menu_book_rounded),
                      title: Text(origen.titol),
                      subtitle: Text(
                        '${origen.autor} · ${origen.pagines} pàgines',
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cercaController,
                  decoration: const InputDecoration(
                    labelText: AppTexts.catalegBuscar,
                    hintText: AppTexts.catalegBuscarHint,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: _buscar,
                ),
                const SizedBox(height: 12),
                if (_resultats.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text(
                      AppTexts.catalegSenseResultats,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ..._resultats.map(
                    (llibre) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              llibre.titol,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text('${llibre.autor} · ${llibre.pagines} pàgines'),
                            if (llibre.editorial.trim().isNotEmpty)
                              Text(
                                '${AppTexts.catalegEditorialLabel}: ${llibre.editorial}',
                              ),
                            if (llibre.isbn.trim().isNotEmpty)
                              Text(
                                '${AppTexts.catalegIsbnLabel}: ${llibre.isbn}',
                              ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                onPressed: _vinculant
                                    ? null
                                    : () => _vincularAmb(llibre),
                                child: const Text(
                                  AppTexts.catalegVincularAmbAquest,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
