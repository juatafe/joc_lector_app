class TipusRepte {
  static const llibres = 'llibres';
  static const pagines = 'pagines';
  static const ressenyes = 'ressenyes';
  static const periode = 'periode';
  static const colleccio = 'colleccio';
  static const lecturesConcretes = 'lectures_concretes';
  static const atrapaBandera = 'atrapa_bandera';
  static const enigma = 'enigma';
  static const bingo = 'bingo';
  static const personalitzat = 'personalitzat';

  static const tots = [
    llibres,
    pagines,
    ressenyes,
    periode,
    colleccio,
    lecturesConcretes,
    atrapaBandera,
    enigma,
    bingo,
    personalitzat,
  ];

  static const avancats = [
    colleccio,
    lecturesConcretes,
    atrapaBandera,
    enigma,
    bingo,
    personalitzat,
  ];

  static bool esAvancat(String tipus) {
    return avancats.contains(tipus);
  }

  static String label(String tipus) {
    switch (tipus) {
      case llibres:
        return 'Llegir llibres';
      case pagines:
        return 'Arribar a pàgines';
      case ressenyes:
        return 'Fer ressenyes';
      case periode:
        return 'Repte per període';
      case colleccio:
        return 'Col·lecció de lectures';
      case lecturesConcretes:
        return 'Lectures concretes';
      case atrapaBandera:
        return 'Gimcana lectora';
      case enigma:
        return 'Enigma lector';
      case bingo:
        return 'Bingo lector';
      case personalitzat:
        return 'Repte personalitzat';
      default:
        return tipus;
    }
  }

  static String labelObjectiu(String tipus) {
    switch (tipus) {
      case llibres:
        return 'llibres revisats';
      case pagines:
        return 'pàgines validades';
      case ressenyes:
        return 'ressenyes acceptades';
      case periode:
        return 'lectures a completar';
      case colleccio:
        return 'fites de col·lecció';
      case lecturesConcretes:
        return 'lectures concretes';
      case atrapaBandera:
        return 'fites';
      case enigma:
        return 'enigmes';
      case bingo:
        return 'caselles';
      case personalitzat:
        return 'fites';
      default:
        return '';
    }
  }
}

class ModeCompletatRepte {
  static const totes = 'totes';
  static const qualsevol = 'qualsevol';
  static const minim = 'minim';
  static const linia = 'linia';
  static const cartoComplet = 'carto_complet';
  static const periodeLecturaRevisada = 'periode_lectura_revisada';
  static const periodeQualsevolLectura = 'periode_qualsevol_lectura';
  static const periodeRessenyaRevisada = 'periode_ressenya_revisada';
}

class FitaRepte {
  const FitaRepte({
    required this.id,
    required this.titol,
    this.descripcio = '',
    this.tipus = '',
    this.criteri = '',
    this.objectiu = 1,
    this.completada = false,
    this.requereixRevisioDocent = true,
  });

  final String id;
  final String titol;
  final String descripcio;
  final String tipus;
  final String criteri;
  final int objectiu;
  final bool completada;
  final bool requereixRevisioDocent;

  FitaRepte copyWith({
    String? id,
    String? titol,
    String? descripcio,
    String? tipus,
    String? criteri,
    int? objectiu,
    bool? completada,
    bool? requereixRevisioDocent,
  }) {
    return FitaRepte(
      id: id ?? this.id,
      titol: titol ?? this.titol,
      descripcio: descripcio ?? this.descripcio,
      tipus: tipus ?? this.tipus,
      criteri: criteri ?? this.criteri,
      objectiu: objectiu ?? this.objectiu,
      completada: completada ?? this.completada,
      requereixRevisioDocent:
          requereixRevisioDocent ?? this.requereixRevisioDocent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titol': titol,
      'descripcio': descripcio,
      'tipus': tipus,
      'criteri': criteri,
      'objectiu': objectiu,
      'completada': completada,
      'requereixRevisioDocent': requereixRevisioDocent,
    };
  }

  factory FitaRepte.fromJson(Map<String, dynamic> json) {
    return FitaRepte(
      id: json['id'] as String? ?? '',
      titol: json['titol'] as String? ?? '',
      descripcio: json['descripcio'] as String? ?? '',
      tipus: json['tipus'] as String? ?? '',
      criteri: json['criteri'] as String? ?? '',
      objectiu: json['objectiu'] as int? ?? 1,
      completada: json['completada'] as bool? ?? false,
      requereixRevisioDocent: json['requereixRevisioDocent'] as bool? ?? true,
    );
  }
}

class RepteLector {
  const RepteLector({
    required this.id,
    required this.titol,
    required this.descripcio,
    required this.tipus,
    required this.objectiu,
    required this.codiClasse,
    this.dataInici = '',
    this.dataFi = '',
    this.actiu = true,
    this.dataCreacio = '',
    this.fites = const [],
    this.etiquetesObjectiu = const [],
    this.llibresObjectiuIds = const [],
    this.modeCompletat = ModeCompletatRepte.totes,
  });

  final String id;
  final String titol;
  final String descripcio;
  final String tipus;
  final int objectiu;
  final String codiClasse;
  final String dataInici;
  final String dataFi;
  final bool actiu;
  final String dataCreacio;
  final List<FitaRepte> fites;
  final List<String> etiquetesObjectiu;
  final List<String> llibresObjectiuIds;
  final String modeCompletat;

  RepteLector copyWith({
    String? id,
    String? titol,
    String? descripcio,
    String? tipus,
    int? objectiu,
    String? codiClasse,
    String? dataInici,
    String? dataFi,
    bool? actiu,
    String? dataCreacio,
    List<FitaRepte>? fites,
    List<String>? etiquetesObjectiu,
    List<String>? llibresObjectiuIds,
    String? modeCompletat,
  }) {
    return RepteLector(
      id: id ?? this.id,
      titol: titol ?? this.titol,
      descripcio: descripcio ?? this.descripcio,
      tipus: tipus ?? this.tipus,
      objectiu: objectiu ?? this.objectiu,
      codiClasse: codiClasse ?? this.codiClasse,
      dataInici: dataInici ?? this.dataInici,
      dataFi: dataFi ?? this.dataFi,
      actiu: actiu ?? this.actiu,
      dataCreacio: dataCreacio ?? this.dataCreacio,
      fites: fites ?? this.fites,
      etiquetesObjectiu: etiquetesObjectiu ?? this.etiquetesObjectiu,
      llibresObjectiuIds: llibresObjectiuIds ?? this.llibresObjectiuIds,
      modeCompletat: modeCompletat ?? this.modeCompletat,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titol': titol,
      'descripcio': descripcio,
      'tipus': tipus,
      'objectiu': objectiu,
      'codiClasse': codiClasse,
      'dataInici': dataInici,
      'dataFi': dataFi,
      'actiu': actiu,
      'dataCreacio': dataCreacio,
      'fites': fites.map((fita) => fita.toJson()).toList(),
      'etiquetesObjectiu': etiquetesObjectiu,
      'llibresObjectiuIds': llibresObjectiuIds,
      'modeCompletat': modeCompletat,
    };
  }

  factory RepteLector.fromJson(Map<String, dynamic> json) {
    final fitesRaw = json['fites'];
    final fites = <FitaRepte>[];

    if (fitesRaw is List) {
      for (final item in fitesRaw) {
        if (item is Map) {
          fites.add(FitaRepte.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return RepteLector(
      id: json['id'] as String? ?? '',
      titol: json['titol'] as String? ?? '',
      descripcio: json['descripcio'] as String? ?? '',
      tipus: json['tipus'] as String? ?? TipusRepte.llibres,
      objectiu: json['objectiu'] as int? ?? 0,
      codiClasse: json['codiClasse'] as String? ?? '',
      dataInici: json['dataInici'] as String? ?? '',
      dataFi: json['dataFi'] as String? ?? '',
      actiu: json['actiu'] as bool? ?? true,
      dataCreacio: json['dataCreacio'] as String? ?? '',
      fites: fites,
      etiquetesObjectiu: _llistaStrings(json['etiquetesObjectiu']),
      llibresObjectiuIds: _llistaStrings(json['llibresObjectiuIds']),
      modeCompletat:
          json['modeCompletat'] as String? ?? ModeCompletatRepte.totes,
    );
  }

  static List<String> _llistaStrings(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value.whereType<String>().toList();
  }
}
