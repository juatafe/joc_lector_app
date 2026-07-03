import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/centre_lector.dart';
import '../models/classe_lectora.dart';
import '../models/docent_centre.dart';
import '../services/centre_storage_service.dart';
import '../services/classes_storage_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import 'professor_classe_detall_page.dart';

class CentreClassesPage extends StatefulWidget {
  const CentreClassesPage({super.key});

  @override
  State<CentreClassesPage> createState() => _CentreClassesPageState();
}

class _CentreClassesPageState extends State<CentreClassesPage> {
  CentreLector? _centre;
  List<ClasseLectora> _classes = [];
  List<DocentCentre> _docents = [];
  bool _carregant = true;
  bool _mostraAntigues = false;

  @override
  void initState() {
    super.initState();
    _carregarDades();
  }

  Future<void> _carregarDades() async {
    final centre = await CentreStorageService.carregarCentre();
    final classes = await ClassesStorageService.carregarClasses();
    final docents = await CentreStorageService.carregarDocents();

    final classesCentre = <ClasseLectora>[];
    var mostraAntigues = false;

    if (centre != null) {
      classesCentre.addAll(
        classes.where((classe) => classe.centreId == centre.id),
      );
      classesCentre.addAll(classes.where((classe) => classe.centreId.isEmpty));
      mostraAntigues = classesCentre.any((classe) => classe.centreId.isEmpty);
    }

    if (!mounted) return;

    setState(() {
      _centre = centre;
      _classes = classesCentre;
      _docents = docents;
      _mostraAntigues = mostraAntigues;
      _carregant = false;
    });
  }

  void _obrirClasse(ClasseLectora classe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfessorClasseDetallPage(classe: classe),
      ),
    );
  }

  Future<void> _assignarDocent(ClasseLectora classe) async {
    final centre = _centre;

    if (centre == null) {
      return;
    }

    final docentsCentre = _docents
        .where((docent) => docent.centreId == centre.id && docent.actiu)
        .toList();

    if (docentsCentre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.centrePrimerAfigDocents)),
      );
      return;
    }

    final docent = await showDialog<DocentCentre>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text(AppTexts.classeAssignarDocent),
          children: docentsCentre.map((docent) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(docent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    docent.nom,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(docent.email),
                ],
              ),
            );
          }).toList(),
        );
      },
    );

    if (docent == null) {
      return;
    }

    final classeActualitzada = classe.copyWith(
      centreId: centre.id,
      docentId: docent.id,
      docentEmail: docent.email,
    );

    await ClassesStorageService.actualitzarClasse(classeActualitzada);
    await _carregarDades();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.classeDocentAssignat)),
    );
  }

  Future<void> _vincularClasseCentre(ClasseLectora classe) async {
    final centre = _centre;

    if (centre == null || classe.centreId.isNotEmpty) {
      return;
    }

    await ClassesStorageService.actualitzarClasse(
      classe.copyWith(centreId: centre.id),
    );
    await _carregarDades();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.classeVinculadaCentre)),
    );
  }

  Future<void> _vincularTotesCentre() async {
    final centre = _centre;

    if (centre == null) {
      return;
    }

    final antigues = _classes.where((classe) => classe.centreId.isEmpty);

    for (final classe in antigues) {
      await ClassesStorageService.actualitzarClasse(
        classe.copyWith(centreId: centre.id),
      );
    }

    await _carregarDades();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppTexts.classeTotesVinculadesCentre)),
    );
  }

  Widget _estatBuit(String text) {
    return Center(
      child: Card(
        color: JocColors.card,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: JocColors.darkGreen),
          ),
        ),
      ),
    );
  }

  Widget _avisAntigues() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JocColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: JocColors.warning.withValues(alpha: 0.35)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: JocColors.warning),
          SizedBox(width: 10),
          Expanded(child: Text(AppTexts.centreClassesAntiguesAvis)),
        ],
      ),
    );
  }

  Widget _avisAntiguesAmbAccio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _avisAntigues(),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: _vincularTotesCentre,
            icon: const Icon(Icons.link_rounded),
            label: const Text(AppTexts.classeVincularTotesCentre),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _classeCard(ClasseLectora classe) {
    final docentText = classe.docentEmail.trim().isEmpty
        ? AppTexts.classeSenseDocent
        : classe.docentEmail;

    return Card(
      color: JocColors.card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: JocColors.green.withValues(alpha: 0.18)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _obrirClasse(classe),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: JocColors.green,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.school_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          classe.nom,
                          style: const TextStyle(
                            color: JocColors.darkGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(classe.curs),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _assignarDocent(classe),
                    icon: const Icon(Icons.assignment_ind_rounded),
                    tooltip: AppTexts.classeAssignarDocent,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _xip('Codi: ${classe.codi}', Icons.qr_code_rounded),
                  _xip(
                    '${classe.alumnes.length} codis',
                    Icons.people_alt_rounded,
                  ),
                  _xip(
                    '${AppTexts.classeDocentResponsable}: $docentText',
                    Icons.badge_rounded,
                  ),
                  if (classe.centreId.isEmpty)
                    ActionChip(
                      avatar: const Icon(Icons.link_rounded, size: 16),
                      label: const Text(AppTexts.classeVincularCentre),
                      onPressed: () => _vincularClasseCentre(classe),
                      backgroundColor: JocColors.warning.withValues(
                        alpha: 0.12,
                      ),
                      side: BorderSide(
                        color: JocColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.assignment_ind_rounded, size: 16),
                    label: const Text(AppTexts.classeAssignarDocent),
                    onPressed: () => _assignarDocent(classe),
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    side: BorderSide(
                      color: JocColors.green.withValues(alpha: 0.22),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _xip(String text, IconData icon) {
    return Chip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      avatar: Icon(icon, size: 16, color: JocColors.green),
      label: Text(
        text,
        style: const TextStyle(
          color: JocColors.darkGreen,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      backgroundColor: Colors.white.withValues(alpha: 0.55),
      side: BorderSide(color: JocColors.green.withValues(alpha: 0.22)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JocPage(
      title: AppTexts.centreClassesTitle,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const JocHeader(
                  icon: Icons.school_rounded,
                  title: AppTexts.centreClassesTitle,
                  subtitle: AppTexts.centreClassesSubtitle,
                  compact: true,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _centre == null
                      ? _estatBuit(AppTexts.centrePrimerConfiguraDades)
                      : _classes.isEmpty
                      ? _estatBuit(AppTexts.centreSenseClasses)
                      : ListView(
                          children: [
                            if (_mostraAntigues) _avisAntiguesAmbAccio(),
                            ..._classes.map(_classeCard),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}
