import 'package:flutter/material.dart';

import '../i18n/app_texts.dart';
import '../models/classe_lectora.dart';
import '../models/notificacio_lectora.dart';
import '../services/cataleg_llibres_service.dart';
import '../services/notificacions_service.dart';
import '../theme/joc_colors.dart';
import '../widgets/joc_header.dart';
import '../widgets/joc_page.dart';
import 'fitxa_llibre_page.dart';

class NotificacionsPage extends StatefulWidget {
  const NotificacionsPage({super.key, this.classe});

  final ClasseLectora? classe;

  @override
  State<NotificacionsPage> createState() => _NotificacionsPageState();
}

class _NotificacionsPageState extends State<NotificacionsPage> {
  bool _carregant = true;
  List<NotificacioLectora> _notificacions = [];

  @override
  void initState() {
    super.initState();
    _carregarNotificacions();
  }

  Future<void> _carregarNotificacions() async {
    setState(() {
      _carregant = true;
    });

    final notificacions = await NotificacionsService.carregarNotificacions();

    if (!mounted) return;

    setState(() {
      _notificacions = notificacions;
      _carregant = false;
    });
  }

  Future<void> _marcarTotesComLlegides() async {
    await NotificacionsService.marcarTotesComLlegides();
    await _carregarNotificacions();
  }

  Future<void> _obrirNotificacio(NotificacioLectora notificacio) async {
    await NotificacionsService.marcarComLlegida(notificacio.id);
    await _carregarNotificacions();

    if (notificacio.llibreId.isEmpty || widget.classe == null) {
      return;
    }

    final cataleg = await CatalegLlibresService.carregarCataleg();
    final index = cataleg.indexWhere(
      (llibre) => llibre.id == notificacio.llibreId,
    );

    if (!mounted) return;

    if (index == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppTexts.fitxaLlibreNoTrobada)),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            FitxaLlibrePage(classe: widget.classe!, llibre: cataleg[index]),
      ),
    );

    _carregarNotificacions();
  }

  String _formatData(String dataIso) {
    final data = DateTime.tryParse(dataIso);

    if (data == null) {
      return dataIso;
    }

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minut = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year} · $hora:$minut';
  }

  IconData _icona(NotificacioLectora notificacio) {
    switch (notificacio.tipus) {
      case NotificacioLectoraTipus.novaRessenya:
        return Icons.rate_review_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final noLlegides = _notificacions
        .where((notificacio) => !notificacio.llegida)
        .length;

    return JocPage(
      title: AppTexts.avisosTitle,
      actions: [
        if (noLlegides > 0)
          IconButton(
            onPressed: _marcarTotesComLlegides,
            icon: const Icon(Icons.done_all_rounded),
            tooltip: AppTexts.marcarTotsLlegits,
          ),
      ],
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _carregant
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const JocHeader(
                  icon: Icons.notifications_rounded,
                  title: AppTexts.avisosTitle,
                  subtitle: AppTexts.avisosSubtitle,
                  compact: true,
                ),
                const SizedBox(height: 16),
                if (_notificacions.isEmpty)
                  const Card(
                    color: JocColors.card,
                    elevation: 0,
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(AppTexts.senseAvisos),
                    ),
                  )
                else
                  ..._notificacions.map((notificacio) {
                    final nova = !notificacio.llegida;

                    return Card(
                      color: nova
                          ? JocColors.danger.withValues(alpha: 0.08)
                          : JocColors.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: (nova ? JocColors.danger : JocColors.green)
                              .withValues(alpha: nova ? 0.30 : 0.14),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: Icon(
                          _icona(notificacio),
                          color: nova ? JocColors.danger : JocColors.green,
                        ),
                        title: Text(
                          notificacio.titol,
                          style: const TextStyle(
                            color: JocColors.darkGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${notificacio.missatge}\n${_formatData(notificacio.dataCreacio)}',
                          ),
                        ),
                        isThreeLine: true,
                        trailing: nova
                            ? Chip(
                                visualDensity: VisualDensity.compact,
                                label: const Text(AppTexts.avisNou),
                                backgroundColor: JocColors.danger.withValues(
                                  alpha: 0.12,
                                ),
                              )
                            : const Icon(Icons.chevron_right_rounded),
                        onTap: () => _obrirNotificacio(notificacio),
                      ),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
