class LlibreCataleg {
  const LlibreCataleg({
    required this.id,
    required this.titol,
    required this.autor,
    required this.pagines,
    this.totalRessenyes = 0,
    this.sumaValoracions = 0,
    this.seguimentActiu = false,
    this.subtitol = '',
    this.editorial = '',
    this.isbn = '',
    this.anyPublicacio = '',
    this.idioma = '',
    this.etiquetes = const [],
    this.sinopsi = '',
    this.portadaUrl = '',
    this.portadaLocalPath = '',
    this.portadaBase64 = '',
    this.pendentRevisio = false,
    this.creatPer = '',
    this.dataCreacio = '',
    this.dataActualitzacio = '',
    this.actiu = true,
  });

  final String id;
  final String titol;
  final String autor;
  final int pagines;
  final int totalRessenyes;
  final int sumaValoracions;
  final bool seguimentActiu;
  final String subtitol;
  final String editorial;
  final String isbn;
  final String anyPublicacio;
  final String idioma;
  final List<String> etiquetes;
  final String sinopsi;
  final String portadaUrl;
  final String portadaLocalPath;
  final String portadaBase64;
  final bool pendentRevisio;
  final String creatPer;
  final String dataCreacio;
  final String dataActualitzacio;
  final bool actiu;

  double get valoracioMitjana {
    if (totalRessenyes == 0) {
      return 0;
    }

    return sumaValoracions / totalRessenyes;
  }

  LlibreCataleg copyWith({
    String? id,
    String? titol,
    String? autor,
    int? pagines,
    int? totalRessenyes,
    int? sumaValoracions,
    bool? seguimentActiu,
    String? subtitol,
    String? editorial,
    String? isbn,
    String? anyPublicacio,
    String? idioma,
    List<String>? etiquetes,
    String? sinopsi,
    String? portadaUrl,
    String? portadaLocalPath,
    String? portadaBase64,
    bool? pendentRevisio,
    String? creatPer,
    String? dataCreacio,
    String? dataActualitzacio,
    bool? actiu,
  }) {
    return LlibreCataleg(
      id: id ?? this.id,
      titol: titol ?? this.titol,
      autor: autor ?? this.autor,
      pagines: pagines ?? this.pagines,
      totalRessenyes: totalRessenyes ?? this.totalRessenyes,
      sumaValoracions: sumaValoracions ?? this.sumaValoracions,
      seguimentActiu: seguimentActiu ?? this.seguimentActiu,
      subtitol: subtitol ?? this.subtitol,
      editorial: editorial ?? this.editorial,
      isbn: isbn ?? this.isbn,
      anyPublicacio: anyPublicacio ?? this.anyPublicacio,
      idioma: idioma ?? this.idioma,
      etiquetes: etiquetes ?? this.etiquetes,
      sinopsi: sinopsi ?? this.sinopsi,
      portadaUrl: portadaUrl ?? this.portadaUrl,
      portadaLocalPath: portadaLocalPath ?? this.portadaLocalPath,
      portadaBase64: portadaBase64 ?? this.portadaBase64,
      pendentRevisio: pendentRevisio ?? this.pendentRevisio,
      creatPer: creatPer ?? this.creatPer,
      dataCreacio: dataCreacio ?? this.dataCreacio,
      dataActualitzacio: dataActualitzacio ?? this.dataActualitzacio,
      actiu: actiu ?? this.actiu,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titol': titol,
      'autor': autor,
      'pagines': pagines,
      'totalRessenyes': totalRessenyes,
      'sumaValoracions': sumaValoracions,
      'seguimentActiu': seguimentActiu,
      'subtitol': subtitol,
      'editorial': editorial,
      'isbn': isbn,
      'anyPublicacio': anyPublicacio,
      'idioma': idioma,
      'etiquetes': etiquetes,
      'sinopsi': sinopsi,
      'portadaUrl': portadaUrl,
      'portadaLocalPath': portadaLocalPath,
      'portadaBase64': portadaBase64,
      'pendentRevisio': pendentRevisio,
      'creatPer': creatPer,
      'dataCreacio': dataCreacio,
      'dataActualitzacio': dataActualitzacio,
      'actiu': actiu,
    };
  }

  factory LlibreCataleg.fromJson(Map<String, dynamic> json) {
    return LlibreCataleg(
      id: _readString(json['id']),
      titol: _readString(json['titol'] ?? json['title']),
      autor: _readString(json['autor'] ?? json['author']),
      pagines: _readInt(json['pagines'] ?? json['pages']),
      totalRessenyes: _readInt(json['totalRessenyes']),
      sumaValoracions: _readInt(json['sumaValoracions']),
      seguimentActiu: _readBool(json['seguimentActiu']),
      subtitol: _readString(json['subtitol'] ?? json['subtitle']),
      editorial: _readString(json['editorial'] ?? json['publisher']),
      isbn: _readString(json['isbn']),
      anyPublicacio: _readString(json['anyPublicacio'] ?? json['year']),
      idioma: _readString(json['idioma'] ?? json['language']),
      etiquetes: _readStringList(json['etiquetes'] ?? json['tags']),
      sinopsi: _readString(json['sinopsi'] ?? json['summary']),
      portadaUrl: _readString(json['portadaUrl'] ?? json['cover_url']),
      portadaLocalPath: _readString(json['portadaLocalPath']),
      portadaBase64: _readString(json['portadaBase64']),
      pendentRevisio: _readBool(
        json['pendentRevisio'] ?? json['pendent_revisio'],
      ),
      creatPer: _readString(json['creatPer']),
      dataCreacio: _readString(json['dataCreacio'] ?? json['created_at']),
      dataActualitzacio: _readString(
        json['dataActualitzacio'] ?? json['updated_at'],
      ),
      actiu: json.containsKey('actiu') ? _readBool(json['actiu']) : true,
    );
  }

  static String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
  }

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }

  static bool _readBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value != 0;
    }

    if (value is String) {
      return value == 'true' || value == '1';
    }

    return false;
  }

  static List<String> _readStringList(dynamic value) {
    if (value is List) {
      return value
          .whereType<dynamic>()
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return value
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return const [];
  }
}
