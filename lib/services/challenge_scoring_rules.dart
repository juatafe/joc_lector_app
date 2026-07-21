import '../models/repte_lector.dart';

class ChallengeScorePreview {
  const ChallengeScorePreview({
    required this.lines,
    required this.maximumPoints,
    required this.completionBonus,
  });

  final List<String> lines;
  final int maximumPoints;
  final int completionBonus;
}

class ChallengeScoringRules {
  static const version = '2026.2';
  static const readingPoints = 2;

  static ChallengeScorePreview preview({
    required String type,
    int requiredItems = 0,
  }) {
    switch (type) {
      case TipusRepte.colleccio:
        return _items(
          requiredItems,
          'lectura requerida de la col·lecció',
          1,
          requiredItems,
        );
      case TipusRepte.lecturesConcretes:
        return _items(requiredItems, 'lectura requerida', 5, 15);
      case TipusRepte.atrapaBandera:
        return _items(requiredItems, 'prova', 5, 20);
      case TipusRepte.enigma:
        return const ChallengeScorePreview(
          lines: ['15 punts en resoldre correctament l’enigma'],
          maximumPoints: 15,
          completionBonus: 15,
        );
      case TipusRepte.bingo:
        return const ChallengeScorePreview(
          lines: [
            '18 punts per completar una línia',
            '108 punts per completar el cartó',
          ],
          maximumPoints: 126,
          completionBonus: 108,
        );
      default:
        return const ChallengeScorePreview(
          lines: ['20 punts en completar l’objectiu'],
          maximumPoints: 20,
          completionBonus: 20,
        );
    }
  }

  static ChallengeScorePreview _items(
    int count,
    String item,
    int pointsPerItem,
    int completionBonus,
  ) {
    final effectiveCount = count < 0 ? 0 : count;
    return ChallengeScorePreview(
      lines: [
        '$pointsPerItem punts per $item completada',
        '$completionBonus punts en completar el repte',
      ],
      maximumPoints: effectiveCount * pointsPerItem + completionBonus,
      completionBonus: completionBonus,
    );
  }
}
