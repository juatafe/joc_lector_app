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

class EstatRepte {
  static const esborrany = 'draft';
  static const publicat = 'published';
  static const ocult = 'hidden';
  static const finalitzat = 'finished';

  static String label(String value) {
    switch (value) {
      case publicat:
        return 'Publicat';
      case ocult:
        return 'Ocult';
      case finalitzat:
        return 'Finalitzat';
      default:
        return 'Esborrany';
    }
  }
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

class LlibreRepte {
  const LlibreRepte({
    required this.id,
    required this.titol,
    this.autor = '',
    this.isbn = '',
  });

  final String id;
  final String titol;
  final String autor;
  final String isbn;

  Map<String, dynamic> toJson() {
    return {'id': id, 'titol': titol, 'autor': autor, 'isbn': isbn};
  }

  factory LlibreRepte.fromJson(Map<String, dynamic> json) {
    return LlibreRepte(
      id: _readString(
        json['id'] ??
            json['llibre_id'] ??
            json['book_id'] ??
            json['cataleg_id'],
      ),
      titol: _readString(json['titol'] ?? json['title'] ?? json['name']),
      autor: _readString(json['autor'] ?? json['author']),
      isbn: _readString(json['isbn']),
    );
  }
}

class BingoCasellaRepte {
  const BingoCasellaRepte({
    required this.id,
    required this.titol,
    this.descripcio = '',
    this.llibres = const [],
    this.completada = false,
    this.tipusCondicio = 'free',
    this.valorCondicio = '',
    this.obligatoria = true,
    this.ordre = 0,
    this.fila = 0,
    this.columna = 0,
    this.instruccio = '',
    this.estat = 'pending',
    this.motiuEstat = '',
    this.lecturaVinculada,
    this.lecturesCompatibles = const [],
    this.dataCompletada = '',
  });

  final String id;
  final String titol;
  final String descripcio;
  final List<LlibreRepte> llibres;
  final bool completada;
  final String tipusCondicio;
  final String valorCondicio;
  final bool obligatoria;
  final int ordre;
  final int fila;
  final int columna;
  final String instruccio;
  final String estat;
  final String motiuEstat;
  final Map<String, dynamic>? lecturaVinculada;
  final List<Map<String, dynamic>> lecturesCompatibles;
  final String dataCompletada;

  String? get configurationError {
    final value = valorCondicio.trim();
    if (tipusCondicio == 'book' && llibres.isEmpty) {
      return 'Selecciona un llibre.';
    }
    if (tipusCondicio == 'min_pages' && (int.tryParse(value) ?? 0) < 1) {
      return 'Introduïx un nombre mínim de pàgines vàlid.';
    }
    if ([
          'genre',
          'author',
          'language',
          'recommendation',
          'free',
        ].contains(tipusCondicio) &&
        value.isEmpty) {
      return 'Falta configurar la condició.';
    }
    return null;
  }

  bool get configurada => configurationError == null;

  BingoCasellaRepte copyWith({
    String? id,
    String? titol,
    String? descripcio,
    List<LlibreRepte>? llibres,
    bool? completada,
  }) {
    return BingoCasellaRepte(
      id: id ?? this.id,
      titol: titol ?? this.titol,
      descripcio: descripcio ?? this.descripcio,
      llibres: llibres ?? this.llibres,
      completada: completada ?? this.completada,
      tipusCondicio: tipusCondicio,
      valorCondicio: valorCondicio,
      obligatoria: obligatoria,
      ordre: ordre,
      fila: fila,
      columna: columna,
      instruccio: instruccio,
      estat: estat,
      motiuEstat: motiuEstat,
      lecturaVinculada: lecturaVinculada,
      lecturesCompatibles: lecturesCompatibles,
      dataCompletada: dataCompletada,
    );
  }

  Map<String, dynamic> toJson() {
    final compatibleBooks = tipusCondicio == 'book'
        ? llibres
        : const <LlibreRepte>[];
    return {
      'id': id,
      'titol': titol,
      'descripcio': descripcio,
      'llibres': compatibleBooks.map((llibre) => llibre.toJson()).toList(),
      'llibre_ids': compatibleBooks.map((llibre) => llibre.id).toList(),
      'completada': completada,
      'condition_type': tipusCondicio,
      'condition_value': valorCondicio,
      'required': obligatoria,
      'order': ordre,
      'row': fila,
      'column': columna,
      'instruction': instruccio,
      'status': estat,
      'status_reason': motiuEstat,
      'linked_reading': lecturaVinculada,
      'compatible_readings': lecturesCompatibles,
      'completion_date': dataCompletada,
    };
  }

  factory BingoCasellaRepte.fromJson(Map<String, dynamic> json) {
    final llibres = <LlibreRepte>[];
    final rawLlibres =
        json['llibres'] ?? json['books'] ?? json['llibre_ids'] ?? const [];

    if (rawLlibres is List) {
      for (final item in rawLlibres) {
        if (item is Map) {
          llibres.add(LlibreRepte.fromJson(Map<String, dynamic>.from(item)));
        } else {
          final id = _readString(item);
          if (id.isNotEmpty) {
            llibres.add(LlibreRepte(id: id, titol: ''));
          }
        }
      }
    }

    return BingoCasellaRepte(
      id: _readString(json['id'] ?? json['casella_id'] ?? json['cell_id']),
      titol: _readString(json['titol'] ?? json['title'] ?? json['name']),
      descripcio: _readString(json['descripcio'] ?? json['description']),
      llibres: llibres,
      completada: _readBool(
        json['completada'] ?? json['completed'] ?? json['done'],
      ),
      tipusCondicio: _readString(json['condition_type']).isEmpty
          ? 'free'
          : _readString(json['condition_type']),
      valorCondicio: _readString(json['condition_value']),
      obligatoria: json.containsKey('required')
          ? _readBool(json['required'])
          : true,
      ordre: _readInt(json['order'] ?? json['position'] ?? json['sequence']),
      fila: _readInt(json['row'] ?? json['grid_row'] ?? json['fila']),
      columna: _readInt(
        json['column'] ?? json['grid_column'] ?? json['columna'],
      ),
      instruccio: _readString(json['instruction'] ?? json['title']),
      estat: _readString(json['status']).isEmpty
          ? (_readBool(json['completed']) ? 'completed' : 'pending')
          : _readString(json['status']),
      motiuEstat: _readString(json['status_reason']),
      lecturaVinculada: json['linked_reading'] is Map
          ? Map<String, dynamic>.from(json['linked_reading'] as Map)
          : null,
      lecturesCompatibles:
          (json['reading_candidates'] ?? json['compatible_readings']) is List
          ? ((json['reading_candidates'] ?? json['compatible_readings'])
                    as List)
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
          : const [],
      dataCompletada: _readString(json['completion_date']),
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
    this.readingsPerCategory = 1,
    this.llibresObjectiuIds = const [],
    this.llibresObjectiu = const [],
    this.bingoCaselles = const [],
    this.modeCompletat = ModeCompletatRepte.totes,
    this.progres = 0,
    this.punts = 0,
    this.completat = false,
    this.status = EstatRepte.esborrany,
    this.publishedAt = '',
    this.finishedAt = '',
    this.participationCount = 0,
    this.bingoRows = 3,
    this.bingoColumns = 3,
    this.bingoLineEnabled = true,
    this.bingoLinePoints = 25,
    this.bingoLineAwardMode = 'all',
    this.bingoLineScope = 'class',
    this.bingoFullEnabled = true,
    this.bingoFullPoints = 100,
    this.bingoFullAwardMode = 'all',
    this.bingoFullScope = 'class',
    this.bingoLineRows = true,
    this.bingoLineColumns = true,
    this.bingoLineDiagonals = true,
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
  final int readingsPerCategory;
  final List<String> llibresObjectiuIds;
  final List<LlibreRepte> llibresObjectiu;
  final List<BingoCasellaRepte> bingoCaselles;
  final String modeCompletat;
  final int progres;
  final int punts;
  final bool completat;
  final String status;
  final String publishedAt;
  final String finishedAt;
  final int participationCount;
  final int bingoRows;
  final int bingoColumns;
  final bool bingoLineEnabled;
  final int bingoLinePoints;
  final String bingoLineAwardMode;
  final String bingoLineScope;
  final bool bingoFullEnabled;
  final int bingoFullPoints;
  final String bingoFullAwardMode;
  final String bingoFullScope;
  final bool bingoLineRows;
  final bool bingoLineColumns;
  final bool bingoLineDiagonals;

  BingoCasellaPosicio bingoPosicio(int index) {
    final casella = bingoCaselles[index];
    final columnesLogiques = bingoColumns > 0 ? bingoColumns : 1;
    final ordreIndex =
        casella.ordre > 0 && casella.ordre <= bingoCaselles.length
        ? casella.ordre - 1
        : index;
    return BingoCasellaPosicio(
      fila: casella.fila > 0
          ? casella.fila
          : (ordreIndex ~/ columnesLogiques) + 1,
      columna: casella.columna > 0
          ? casella.columna
          : (ordreIndex % columnesLogiques) + 1,
      numero: ordreIndex + 1,
      total: bingoCaselles.length,
    );
  }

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
    int? readingsPerCategory,
    List<String>? llibresObjectiuIds,
    List<LlibreRepte>? llibresObjectiu,
    List<BingoCasellaRepte>? bingoCaselles,
    String? modeCompletat,
    int? progres,
    int? punts,
    bool? completat,
    String? status,
    String? publishedAt,
    String? finishedAt,
    int? participationCount,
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
      readingsPerCategory: readingsPerCategory ?? this.readingsPerCategory,
      llibresObjectiuIds: llibresObjectiuIds ?? this.llibresObjectiuIds,
      llibresObjectiu: llibresObjectiu ?? this.llibresObjectiu,
      bingoCaselles: bingoCaselles ?? this.bingoCaselles,
      modeCompletat: modeCompletat ?? this.modeCompletat,
      progres: progres ?? this.progres,
      punts: punts ?? this.punts,
      completat: completat ?? this.completat,
      status: status ?? this.status,
      publishedAt: publishedAt ?? this.publishedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      participationCount: participationCount ?? this.participationCount,
      bingoRows: bingoRows,
      bingoColumns: bingoColumns,
      bingoLineEnabled: bingoLineEnabled,
      bingoLinePoints: bingoLinePoints,
      bingoLineAwardMode: bingoLineAwardMode,
      bingoLineScope: bingoLineScope,
      bingoFullEnabled: bingoFullEnabled,
      bingoFullPoints: bingoFullPoints,
      bingoFullAwardMode: bingoFullAwardMode,
      bingoFullScope: bingoFullScope,
      bingoLineRows: bingoLineRows,
      bingoLineColumns: bingoLineColumns,
      bingoLineDiagonals: bingoLineDiagonals,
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
      'readings_per_category': readingsPerCategory,
      'llibresObjectiuIds': llibresObjectiuIds,
      'llibre_ids': llibresObjectiuIds,
      'llibresObjectiu': llibresObjectiu
          .map((llibre) => llibre.toJson())
          .toList(),
      'llibres': llibresObjectiu.map((llibre) => llibre.toJson()).toList(),
      'bingo_caselles': bingoCaselles
          .map((casella) => casella.toJson())
          .toList(),
      'modeCompletat': modeCompletat,
      'mode_completat': modeCompletat,
      'progres': progres,
      'punts': punts,
      'completat': completat,
      'status': status,
      'published_at': publishedAt,
      'finished_at': finishedAt,
      'participation_count': participationCount,
      'bingo_rows': bingoRows,
      'bingo_columns': bingoColumns,
      'bingo_line_enabled': bingoLineEnabled,
      'bingo_line_points': bingoLinePoints,
      'bingo_line_award_mode': bingoLineAwardMode,
      'bingo_line_scope': bingoLineScope,
      'bingo_full_enabled': bingoFullEnabled,
      'bingo_full_points': bingoFullPoints,
      'bingo_full_award_mode': bingoFullAwardMode,
      'bingo_full_scope': bingoFullScope,
      'bingo_line_rows': bingoLineRows,
      'bingo_line_columns': bingoLineColumns,
      'bingo_line_diagonals': bingoLineDiagonals,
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

    final llibresObjectiu = _llistaLlibres(
      json['llibresObjectiu'] ?? json['llibres'] ?? json['books'],
    );
    final llibresObjectiuIds = _llistaStrings(
      json['llibresObjectiuIds'] ?? json['llibre_ids'] ?? json['book_ids'],
    );
    final bingoCaselles = _llistaCaselles(
      json['bingoCaselles'] ?? json['bingo_caselles'] ?? json['bingo_cells'],
    );

    final rawTipus = _readString(
      json['tipus'] ?? json['type'] ?? json['challenge_type'],
    );
    final tipus = switch (rawTipus) {
      'collection' ||
      'reading_collection' ||
      'collection_challenge' => TipusRepte.colleccio,
      'reading_count' || 'books' => TipusRepte.llibres,
      'pages' => TipusRepte.pagines,
      'reviews' => TipusRepte.ressenyes,
      'period' => TipusRepte.periode,
      'specific_books' => TipusRepte.lecturesConcretes,
      'scavenger_hunt' => TipusRepte.atrapaBandera,
      'riddle' => TipusRepte.enigma,
      '' => TipusRepte.llibres,
      _ => rawTipus,
    };

    return RepteLector(
      id: _readString(json['id'] ?? json['server_id']),
      titol: _readString(json['titol'] ?? json['name'] ?? json['title']),
      descripcio: _readString(
        json['descripcio'] ?? json['description'] ?? json['resum'],
      ),
      tipus: tipus,
      objectiu: _readInt(json['objectiu'] ?? json['target'] ?? json['goal']),
      codiClasse: _readString(
        json['codiClasse'] ?? json['codi_classe'] ?? json['class_code'],
      ),
      dataInici: _readString(json['dataInici'] ?? json['data_inici']),
      dataFi: _readString(json['dataFi'] ?? json['data_fi']),
      actiu: json.containsKey('actiu') || json.containsKey('active')
          ? _readBool(json['actiu'] ?? json['active'])
          : true,
      dataCreacio: _readString(json['dataCreacio'] ?? json['created_at']),
      fites: fites,
      etiquetesObjectiu: _llistaStrings(
        json['etiquetesObjectiu'] ?? json['etiquetes'] ?? json['tags'],
      ),
      readingsPerCategory: _readInt(
        json['readings_per_category'] ?? json['lectures_per_categoria'],
      ).clamp(1, 3),
      llibresObjectiuIds: llibresObjectiuIds.isNotEmpty
          ? llibresObjectiuIds
          : llibresObjectiu.map((llibre) => llibre.id).toList(),
      llibresObjectiu: llibresObjectiu,
      bingoCaselles: bingoCaselles,
      modeCompletat:
          _readString(json['modeCompletat'] ?? json['mode_completat']).isEmpty
          ? ModeCompletatRepte.totes
          : _readString(json['modeCompletat'] ?? json['mode_completat']),
      progres: _readInt(json['progres'] ?? json['progress']),
      punts: _readInt(json['punts'] ?? json['points']),
      completat: _readBool(json['completat'] ?? json['completed']),
      status: _readString(json['status'] ?? json['estat']).isNotEmpty
          ? _readString(json['status'] ?? json['estat'])
          : (_readBool(json['actiu'] ?? json['active'])
                ? EstatRepte.publicat
                : EstatRepte.ocult),
      publishedAt: _readString(json['published_at'] ?? json['publishedAt']),
      finishedAt: _readString(json['finished_at'] ?? json['finishedAt']),
      participationCount: _readInt(
        json['participation_count'] ?? json['participationCount'],
      ),
      bingoRows: _readInt(json['bingo_rows']) > 0
          ? _readInt(json['bingo_rows'])
          : 3,
      bingoColumns: _readInt(json['bingo_columns'] ?? json['grid_columns']) > 0
          ? _readInt(json['bingo_columns'] ?? json['grid_columns'])
          : 3,
      bingoLineEnabled: json.containsKey('bingo_line_enabled')
          ? _readBool(json['bingo_line_enabled'])
          : true,
      bingoLinePoints: _readInt(json['bingo_line_points']),
      bingoLineAwardMode: _readString(json['bingo_line_award_mode']).isEmpty
          ? 'all'
          : _readString(json['bingo_line_award_mode']),
      bingoLineScope: _readString(json['bingo_line_scope']).isEmpty
          ? 'class'
          : _readString(json['bingo_line_scope']),
      bingoFullEnabled: json.containsKey('bingo_full_enabled')
          ? _readBool(json['bingo_full_enabled'])
          : true,
      bingoFullPoints: _readInt(json['bingo_full_points']),
      bingoFullAwardMode: _readString(json['bingo_full_award_mode']).isEmpty
          ? 'all'
          : _readString(json['bingo_full_award_mode']),
      bingoFullScope: _readString(json['bingo_full_scope']).isEmpty
          ? 'class'
          : _readString(json['bingo_full_scope']),
      bingoLineRows:
          !json.containsKey('bingo_line_rows') ||
          _readBool(json['bingo_line_rows']),
      bingoLineColumns:
          !json.containsKey('bingo_line_columns') ||
          _readBool(json['bingo_line_columns']),
      bingoLineDiagonals:
          !json.containsKey('bingo_line_diagonals') ||
          _readBool(json['bingo_line_diagonals']),
    );
  }

  static List<String> _llistaStrings(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .map((item) => _readString(item).trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static List<LlibreRepte> _llistaLlibres(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .map((item) {
          if (item is Map) {
            return LlibreRepte.fromJson(Map<String, dynamic>.from(item));
          }
          final id = _readString(item);
          return id.isEmpty ? null : LlibreRepte(id: id, titol: '');
        })
        .whereType<LlibreRepte>()
        .toList();
  }

  static List<BingoCasellaRepte> _llistaCaselles(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .whereType<Map>()
        .map(
          (item) => BingoCasellaRepte.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}

class BingoCasellaPosicio {
  const BingoCasellaPosicio({
    required this.fila,
    required this.columna,
    required this.numero,
    required this.total,
  });

  final int fila;
  final int columna;
  final int numero;
  final int total;

  String get titol => 'Fila $fila · Columna $columna';
  String get resum => 'Casella $numero de $total';
  String get etiqueta => 'F$fila · C$columna';
}

String _readString(dynamic value) {
  if (value == null || value == false) {
    return '';
  }

  return value.toString();
}

int _readInt(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is double) {
    return value.toInt();
  }

  if (value is String) {
    return int.tryParse(value.trim()) ?? 0;
  }

  return 0;
}

bool _readBool(dynamic value) {
  if (value is bool) {
    return value;
  }

  if (value is int) {
    return value != 0;
  }

  if (value is String) {
    final normalized = value.trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }

  return false;
}
