import 'package:flutter/material.dart';

import '../widgets/responsive_layout.dart';

import '../i18n/app_texts.dart';
import '../models/odoo_sync.dart';
import '../models/effective_student_session.dart';
import '../services/odoo_api_service.dart';

class RankingAlumnePage extends StatefulWidget {
  const RankingAlumnePage({super.key, this.effectiveSession});

  final EffectiveStudentSession? effectiveSession;

  @override
  State<RankingAlumnePage> createState() => _RankingAlumnePageState();
}

class _RankingAlumnePageState extends State<RankingAlumnePage> {
  OdooRankingMeu? _ranking;
  String _error = '';
  bool _carregant = true;
  bool _senseSessio = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregant = true;
      _error = '';
      _senseSessio = false;
    });

    try {
      final session = await EffectiveStudentSession.resolve(
        delegatedSession: widget.effectiveSession,
      );

      if (!session.hasEffectiveStudentAccess) {
        if (!mounted) {
          return;
        }

        setState(() {
          _ranking = null;
          _carregant = false;
          _senseSessio = true;
        });

        return;
      }

      final ranking = await OdooApiService().carregarRankingMeu(
        token: session.token,
        appUid: session.studentId,
      );

      if (!mounted) return;

      setState(() {
        _ranking = ranking;
        _carregant = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _carregant = false;
      });
    }
  }

  String _distanceText(OdooRankingMeu ranking) {
    if (ranking.totalClasse == 1) {
      return 'Eres el primer participant de la classificació';
    }
    if (ranking.posicioClasse == 1) {
      final leaders = ranking.entries
          .where((entry) => !entry.separator && entry.position == 1)
          .length;
      return leaders > 1
          ? 'Compartixes la primera posició'
          : 'Estàs en la primera posició';
    }
    return 'A ${ranking.pointsToNextPosition} punts de la posició següent';
  }

  @override
  Widget build(BuildContext context) {
    final ranking = _ranking;

    return ResponsiveScaffold(
      backgroundColor: const Color(0xFFF7F3E8),
      appBar: AppBar(
        title: const Text('Classificació lectora'),
        backgroundColor: const Color(0xFFF7F3E8),
        actions: [
          IconButton(
            onPressed: _carregar,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualitzar',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _carregant
              ? const Center(child: CircularProgressIndicator())
              : _senseSessio
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.link_off_rounded,
                        size: 72,
                        color: Color(0xFF3F7D58),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppTexts.rankingSenseSessioTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        AppTexts.rankingSenseSessioSubtitle,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ranking == null
              ? Center(
                  child: Text(
                    _error.isEmpty
                        ? 'No hi ha informació de punts disponible.'
                        : 'No s’ha pogut carregar la posició.\n$_error',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 80,
                      color: Color(0xFF3F7D58),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Classificació lectora',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Classificació de la classe',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    if (!ranking.rankingVisible) ...[
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.stars_rounded),
                          title: const Text('Punts lectors'),
                          subtitle: Text('${ranking.puntsTotals} punts'),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'La classificació no està visible en esta classe.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else ...[
                      Card(
                        color: const Color(0xFFE3EFE5),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'La meua posició',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Posició ${ranking.posicioClasse} de ${ranking.totalClasse}',
                              ),
                              Text('${ranking.puntsTotals} punts'),
                              Text(_distanceText(ranking)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...ranking.entries.map((entry) {
                        if (entry.separator) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              '…',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 24),
                            ),
                          );
                        }
                        return Card(
                          color: entry.isCurrent
                              ? const Color(0xFFE3EFE5)
                              : null,
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${entry.position}'),
                            ),
                            title: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(entry.readerAlias),
                                if (entry.isCurrent)
                                  const Chip(label: Text('Tu')),
                              ],
                            ),
                            subtitle: Text(
                              '${entry.totalPoints} punts · '
                              '${entry.validatedBooks} lectures validades · '
                              '${entry.completedChallenges} reptes completats',
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
