import 'centre_lector.dart';
import 'classe_lectora.dart';
import 'llibre.dart';
import 'repte_lector.dart';

class AccesAlumneOdoo {
  const AccesAlumneOdoo({
    required this.classe,
    required this.alumne,
    this.token = '',
    this.centre,
    this.config = const {},
    this.lectures = const [],
    this.passaportHistoric = const [],
  });

  final String token;
  final ClasseLectora classe;
  final AlumneClasse alumne;
  final CentreLector? centre;
  final Map<String, dynamic> config;
  final List<Llibre> lectures;
  final List<Llibre> passaportHistoric;

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'classe': classe.toJson(),
      'alumne': alumne.toJson(),
      'centre': centre?.toJson(),
      'config': config,
      'lectures': lectures.map((lectura) => lectura.toJson()).toList(),
      'passaportHistoric': passaportHistoric
          .map((lectura) => lectura.toJson())
          .toList(),
    };
  }

  factory AccesAlumneOdoo.fromJson(Map<String, dynamic> json) {
    return AccesAlumneOdoo(
      token: _token(json['token']),
      classe: ClasseLectora.fromJson(_map(json['classe'])),
      alumne: AlumneClasse.fromJson(_map(json['alumne'])),
      centre: json['centre'] is Map
          ? CentreLector.fromJson(Map<String, dynamic>.from(json['centre']))
          : null,
      config: _map(json['config']),
      lectures: _lectures(json['lectures']),
      passaportHistoric: _lectures(
        json['passaportHistoric'] ?? json['passaport_historic'],
      ),
    );
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return const {};
  }

  static String _token(dynamic value) {
    if (value is String) {
      return value;
    }

    if (value is Map) {
      return value['access_token']?.toString() ??
          value['accessToken']?.toString() ??
          '';
    }

    return '';
  }

  static List<Llibre> _lectures(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map((item) => Llibre.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

class OdooRankingMeu {
  const OdooRankingMeu({
    this.puntsTotals = 0,
    this.posicioClasse = 0,
    this.totalClasse = 0,
    this.posicioCentre = 0,
    this.totalCentre = 0,
    this.posicioGlobal = 0,
    this.totalGlobal = 0,
    this.readerAlias = '',
    this.validatedBooks = 0,
    this.validatedPages = 0,
    this.readingPoints = 0,
    this.challengePoints = 0,
    this.adjustmentPoints = 0,
    this.completedChallenges = 0,
    this.pointsToNextPosition = 0,
    this.rankingVisible = false,
    this.entries = const [],
  });

  final int puntsTotals;
  final int posicioClasse;
  final int totalClasse;
  final int posicioCentre;
  final int totalCentre;
  final int posicioGlobal;
  final int totalGlobal;
  final String readerAlias;
  final int validatedBooks;
  final int validatedPages;
  final int readingPoints;
  final int challengePoints;
  final int adjustmentPoints;
  final int completedChallenges;
  final int pointsToNextPosition;
  final bool rankingVisible;
  final List<OdooRankingEntry> entries;

  factory OdooRankingMeu.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : json;
    final rawEntries = json['ranking'] is List
        ? json['ranking'] as List
        : const [];
    return OdooRankingMeu(
      puntsTotals: _int(
        summary['total_points'] ??
            summary['punts_totals'] ??
            summary['puntsTotals'],
      ),
      posicioClasse: _int(
        summary['position'] ??
            summary['posicio_classe'] ??
            summary['posicioClasse'],
      ),
      totalClasse: _int(
        summary['participants'] ??
            summary['total_classe'] ??
            summary['totalClasse'],
      ),
      posicioCentre: _int(json['posicio_centre'] ?? json['posicioCentre']),
      totalCentre: _int(json['total_centre'] ?? json['totalCentre']),
      posicioGlobal: _int(json['posicio_global'] ?? json['posicioGlobal']),
      totalGlobal: _int(json['total_global'] ?? json['totalGlobal']),
      readerAlias: '${summary['reader_alias'] ?? ''}',
      validatedBooks: _int(summary['validated_books']),
      validatedPages: _int(summary['validated_pages']),
      readingPoints: _int(summary['reading_points']),
      challengePoints: _int(summary['challenge_points']),
      adjustmentPoints: _int(summary['adjustment_points']),
      completedChallenges: _int(summary['completed_challenges']),
      pointsToNextPosition: _int(summary['points_to_next_position']),
      rankingVisible:
          summary['ranking_visible'] == true || json['ranking_visible'] == true,
      entries: rawEntries
          .whereType<Map>()
          .map(
            (item) =>
                OdooRankingEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class OdooRankingEntry {
  const OdooRankingEntry({
    this.position = 0,
    this.readerAlias = '',
    this.totalPoints = 0,
    this.validatedBooks = 0,
    this.completedChallenges = 0,
    this.isCurrent = false,
    this.separator = false,
  });

  final int position;
  final String readerAlias;
  final int totalPoints;
  final int validatedBooks;
  final int completedChallenges;
  final bool isCurrent;
  final bool separator;

  factory OdooRankingEntry.fromJson(Map<String, dynamic> json) =>
      OdooRankingEntry(
        position: OdooRankingMeu._int(json['position']),
        readerAlias: '${json['reader_alias'] ?? ''}',
        totalPoints: OdooRankingMeu._int(json['total_points']),
        validatedBooks: OdooRankingMeu._int(json['validated_books']),
        completedChallenges: OdooRankingMeu._int(json['completed_challenges']),
        isCurrent: json['is_current'] == true,
        separator: json['separator'] == true,
      );
}

class OdooSyncLecturesResult {
  const OdooSyncLecturesResult({this.lectures = const []});

  final List<Llibre> lectures;

  factory OdooSyncLecturesResult.fromJson(Map<String, dynamic> json) {
    final rawLectures =
        json['lectures_sincronitzades'] ??
        json['lectures'] ??
        json['readings'] ??
        const [];

    if (rawLectures is! List) {
      return const OdooSyncLecturesResult();
    }

    return OdooSyncLecturesResult(
      lectures: rawLectures
          .whereType<Map>()
          .map((item) => Llibre.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

class SnapshotDocentOdoo {
  const SnapshotDocentOdoo({
    this.centre,
    this.classes = const [],
    this.reptes = const [],
  });

  final CentreLector? centre;
  final List<ClasseLectora> classes;
  final List<RepteLector> reptes;

  Map<String, dynamic> toJson() {
    return {
      'centre': centre?.toJson(),
      'classes': classes.map((classe) => classe.toJson()).toList(),
      'reptes': reptes.map((repte) => repte.toJson()).toList(),
    };
  }

  factory SnapshotDocentOdoo.fromJson(Map<String, dynamic> json) {
    return SnapshotDocentOdoo(
      centre: json['centre'] is Map
          ? CentreLector.fromJson(Map<String, dynamic>.from(json['centre']))
          : null,
      classes: _classes(json['classes']),
      reptes: _reptes(json['reptes']),
    );
  }

  static List<ClasseLectora> _classes(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map((item) => ClasseLectora.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static List<RepteLector> _reptes(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map((item) => RepteLector.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

class ResumPublicOdoo {
  const ResumPublicOdoo({
    required this.centreId,
    required this.curs,
    this.llibresLlegits = 0,
    this.paginesValidades = 0,
    this.ressenyesPubliques = 0,
    this.ranquingPublicActiu = false,
  });

  final String centreId;
  final String curs;
  final int llibresLlegits;
  final int paginesValidades;
  final int ressenyesPubliques;
  final bool ranquingPublicActiu;

  factory ResumPublicOdoo.fromJson(Map<String, dynamic> json) {
    return ResumPublicOdoo(
      centreId: json['centreId']?.toString() ?? '',
      curs: json['curs'] as String? ?? '',
      llibresLlegits: _int(json['llibresLlegits']),
      paginesValidades: _int(json['paginesValidades']),
      ressenyesPubliques: _int(json['ressenyesPubliques']),
      ranquingPublicActiu:
          json['ranquingPublicActiu'] as bool? ??
          json['publicRankingEnabled'] as bool? ??
          false,
    );
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
