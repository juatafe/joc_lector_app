class LlibreEstat {
  static const perLlegir = 'per_llegir';
  static const llegint = 'llegint';
  static const llegit = 'llegit';
  static const abandonat = 'abandonat';

  static const tots = [perLlegir, llegint, llegit, abandonat];

  static String label(String estat) {
    switch (estat) {
      case llegint:
        return 'Llegint';
      case llegit:
        return 'Acabat';
      case abandonat:
        return 'Abandonat';
      case perLlegir:
      default:
        return 'Pendent';
    }
  }

  static String normalitzar(String estat) {
    switch (estat.trim().toLowerCase()) {
      case 'reading':
      case 'llegint':
        return llegint;
      case 'finished':
      case 'acabat':
      case 'llegit':
        return llegit;
      case 'abandoned':
      case 'abandonat':
        return abandonat;
      case 'pending':
      case 'pendent':
      case 'per_llegir':
      default:
        return perLlegir;
    }
  }

  static String formatData(String dataIso) {
    final parts = dataIso.split('-');

    if (parts.length != 3) {
      return dataIso;
    }

    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

class LlibreValidacio {
  static const noEnviat = 'no_enviat';
  static const pendent = 'pendent';
  static const validat = 'validat';
  static const calAmpliar = 'cal_ampliar';
  static const noValidat = 'no_validat';

  static const tots = [noEnviat, pendent, validat, calAmpliar, noValidat];

  static String label(String estat) {
    switch (estat) {
      case pendent:
        return 'Pendent de revisió';
      case validat:
        return 'Validada';
      case calAmpliar:
        return 'Cal completar';
      case noValidat:
        return 'No acceptada';
      case noEnviat:
      default:
        return 'No enviada';
    }
  }
}

class LlibreSyncStatus {
  static const pendent = 'pendent';
  static const sincronitzat = 'sincronitzat';
  static const error = 'error';

  static const tots = [pendent, sincronitzat, error];
}

class Llibre {
  const Llibre({
    required this.titol,
    required this.autor,
    required this.pagines,
    this.llibreId = '',
    this.isbn = '',
    this.editorial = '',
    this.portadaUrl = '',
    this.portadaLocalPath = '',
    this.ressenya = '',
    this.valoracio = 0,
    this.estat = LlibreEstat.perLlegir,
    this.dataInici = '',
    this.dataFi = '',
    this.dataLectura = '',
    this.validacio = LlibreValidacio.noEnviat,
    this.comentariProfessor = '',
    this.visiblePublicament = false,
    this.evidenciaPreguntaResum = '',
    this.evidenciaResum = '',
    this.evidenciaPreguntaEscena = '',
    this.evidenciaEscena = '',
    this.evidenciaPreguntaPersonatge = '',
    this.evidenciaPersonatge = '',
    this.evidenciaPreguntaOpinio = '',
    this.evidenciaOpinio = '',
    this.arxivat = false,
    this.dataAfegit = '',
    this.dataActualitzacio = '',
    this.codiClasse = '',
    this.alumneId = '',
    this.alumneEtiqueta = '',
    this.codiAcces = '',
    this.clientUid = '',
    this.serverId = '',
    this.syncStatus = LlibreSyncStatus.pendent,
    this.lastSyncAt = '',
    this.syncError = '',
  });

  final String titol;
  final String autor;
  final int pagines;
  final String llibreId;
  final String isbn;
  final String editorial;
  final String portadaUrl;
  final String portadaLocalPath;
  final String ressenya;
  final int valoracio;
  final String estat;
  final String dataInici;
  final String dataFi;
  final String dataLectura;

  final String validacio;
  final String comentariProfessor;
  final bool visiblePublicament;

  final String evidenciaPreguntaResum;
  final String evidenciaResum;

  final String evidenciaPreguntaEscena;
  final String evidenciaEscena;

  final String evidenciaPreguntaPersonatge;
  final String evidenciaPersonatge;

  final String evidenciaPreguntaOpinio;
  final String evidenciaOpinio;

  final bool arxivat;
  final String dataAfegit;
  final String dataActualitzacio;
  final String codiClasse;
  final String alumneId;
  final String alumneEtiqueta;
  final String codiAcces;
  final String clientUid;
  final String serverId;
  final String syncStatus;
  final String lastSyncAt;
  final String syncError;

  bool get teEvidenciaCompleta {
    return evidenciaResum.trim().length >= 20 &&
        evidenciaEscena.trim().length >= 20 &&
        evidenciaPersonatge.trim().length >= 20 &&
        evidenciaOpinio.trim().length >= 20;
  }

  Llibre copyWith({
    String? titol,
    String? autor,
    int? pagines,
    String? llibreId,
    String? isbn,
    String? editorial,
    String? portadaUrl,
    String? portadaLocalPath,
    String? ressenya,
    int? valoracio,
    String? estat,
    String? dataInici,
    String? dataFi,
    String? dataLectura,
    String? validacio,
    String? comentariProfessor,
    bool? visiblePublicament,
    String? evidenciaPreguntaResum,
    String? evidenciaResum,
    String? evidenciaPreguntaEscena,
    String? evidenciaEscena,
    String? evidenciaPreguntaPersonatge,
    String? evidenciaPersonatge,
    String? evidenciaPreguntaOpinio,
    String? evidenciaOpinio,
    bool? arxivat,
    String? dataAfegit,
    String? dataActualitzacio,
    String? codiClasse,
    String? alumneId,
    String? alumneEtiqueta,
    String? codiAcces,
    String? clientUid,
    String? serverId,
    String? syncStatus,
    String? lastSyncAt,
    String? syncError,
  }) {
    return Llibre(
      titol: titol ?? this.titol,
      autor: autor ?? this.autor,
      pagines: pagines ?? this.pagines,
      llibreId: llibreId ?? this.llibreId,
      isbn: isbn ?? this.isbn,
      editorial: editorial ?? this.editorial,
      portadaUrl: portadaUrl ?? this.portadaUrl,
      portadaLocalPath: portadaLocalPath ?? this.portadaLocalPath,
      ressenya: ressenya ?? this.ressenya,
      valoracio: valoracio ?? this.valoracio,
      estat: estat ?? this.estat,
      dataInici: dataInici ?? this.dataInici,
      dataFi: dataFi ?? this.dataFi,
      dataLectura: dataLectura ?? this.dataLectura,
      validacio: validacio ?? this.validacio,
      comentariProfessor: comentariProfessor ?? this.comentariProfessor,
      visiblePublicament: visiblePublicament ?? this.visiblePublicament,
      evidenciaPreguntaResum:
          evidenciaPreguntaResum ?? this.evidenciaPreguntaResum,
      evidenciaResum: evidenciaResum ?? this.evidenciaResum,
      evidenciaPreguntaEscena:
          evidenciaPreguntaEscena ?? this.evidenciaPreguntaEscena,
      evidenciaEscena: evidenciaEscena ?? this.evidenciaEscena,
      evidenciaPreguntaPersonatge:
          evidenciaPreguntaPersonatge ?? this.evidenciaPreguntaPersonatge,
      evidenciaPersonatge: evidenciaPersonatge ?? this.evidenciaPersonatge,
      evidenciaPreguntaOpinio:
          evidenciaPreguntaOpinio ?? this.evidenciaPreguntaOpinio,
      evidenciaOpinio: evidenciaOpinio ?? this.evidenciaOpinio,
      arxivat: arxivat ?? this.arxivat,
      dataAfegit: dataAfegit ?? this.dataAfegit,
      dataActualitzacio: dataActualitzacio ?? this.dataActualitzacio,
      codiClasse: codiClasse ?? this.codiClasse,
      alumneId: alumneId ?? this.alumneId,
      alumneEtiqueta: alumneEtiqueta ?? this.alumneEtiqueta,
      codiAcces: codiAcces ?? this.codiAcces,
      clientUid: clientUid ?? this.clientUid,
      serverId: serverId ?? this.serverId,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      syncError: syncError ?? this.syncError,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titol': titol,
      'autor': autor,
      'pagines': pagines,
      'llibreId': llibreId,
      'isbn': isbn,
      'editorial': editorial,
      'portadaUrl': portadaUrl,
      'portadaLocalPath': portadaLocalPath,
      'ressenya': ressenya,
      'valoracio': valoracio,
      'estat': estat,
      'dataInici': dataInici,
      'dataFi': dataFi,
      'dataLectura': dataLectura,
      'validacio': validacio,
      'estatValidacio': validacio,
      'comentariProfessor': comentariProfessor,
      'visiblePublicament': visiblePublicament,
      'evidenciaPreguntaResum': evidenciaPreguntaResum,
      'evidenciaResum': evidenciaResum,
      'evidenciaPreguntaEscena': evidenciaPreguntaEscena,
      'evidenciaEscena': evidenciaEscena,
      'evidenciaPreguntaPersonatge': evidenciaPreguntaPersonatge,
      'evidenciaPersonatge': evidenciaPersonatge,
      'evidenciaPreguntaOpinio': evidenciaPreguntaOpinio,
      'evidenciaOpinio': evidenciaOpinio,
      'arxivat': arxivat,
      'dataAfegit': dataAfegit,
      'dataActualitzacio': dataActualitzacio,
      'codiClasse': codiClasse,
      'alumneId': alumneId,
      'alumneEtiqueta': alumneEtiqueta,
      'codiAcces': codiAcces,
      'clientUid': clientUid,
      'serverId': serverId,
      'syncStatus': syncStatus,
      'lastSyncAt': lastSyncAt,
      'syncError': syncError,
    };
  }

  factory Llibre.fromJson(Map<String, dynamic> json) {
    final estat = _readString(
      json['estat_app'] ?? json['estatApp'] ?? json['estat'] ?? json['status'],
    );
    final validacio = _readString(
      json['validacio'] ??
          json['estatValidacio'] ??
          json['estat_validacio'] ??
          json['validation'],
    );
    final syncStatus = _readString(json['syncStatus'] ?? json['sync_status']);

    return Llibre(
      titol: _readString(json['titol'] ?? json['title']),
      autor: _readString(json['autor'] ?? json['author']),
      pagines: _readInt(json['pagines']),
      llibreId: _readString(
        json['llibreId'] ??
            json['llibre_id'] ??
            json['llibreCatalegId'] ??
            json['bookCatalogId'],
      ),
      isbn: _readString(json['isbn']),
      editorial: _readString(json['editorial'] ?? json['publisher']),
      portadaUrl: _readString(json['portadaUrl']),
      portadaLocalPath: _readString(json['portadaLocalPath']),
      ressenya: _readString(json['ressenya'] ?? json['review']),
      valoracio: _readInt(json['valoracio'] ?? json['rating']),
      estat: LlibreEstat.normalitzar(estat),
      dataInici: _readString(
        json['dataInici'] ?? json['data_inici'] ?? json['startedAt'],
      ),
      dataFi: _readString(json['dataFi'] ?? json['data_fi']).isNotEmpty
          ? _readString(json['dataFi'] ?? json['data_fi'])
          : _readString(json['dataLectura'] ?? json['finishedAt']),
      dataLectura: _readString(json['dataLectura'] ?? json['data_fi']),
      validacio: LlibreValidacio.tots.contains(validacio)
          ? validacio
          : LlibreValidacio.noEnviat,
      comentariProfessor: _readString(json['comentariProfessor']),
      visiblePublicament: _readBool(
        json['visiblePublicament'] ??
            json['visible_publicament'] ??
            json['publiclyVisible'],
      ),
      evidenciaPreguntaResum: _readString(json['evidenciaPreguntaResum']),
      evidenciaResum: _readString(json['evidenciaResum']),
      evidenciaPreguntaEscena: _readString(json['evidenciaPreguntaEscena']),
      evidenciaEscena: _readString(json['evidenciaEscena']),
      evidenciaPreguntaPersonatge: _readString(
        json['evidenciaPreguntaPersonatge'],
      ),
      evidenciaPersonatge: _readString(json['evidenciaPersonatge']),
      evidenciaPreguntaOpinio: _readString(json['evidenciaPreguntaOpinio']),
      evidenciaOpinio: _readString(json['evidenciaOpinio']),
      arxivat: _readBool(json['arxivat']),
      dataAfegit: _readString(json['dataAfegit'] ?? json['createdAt']),
      dataActualitzacio: _readString(
        json['dataActualitzacio'] ?? json['updatedAt'],
      ),
      codiClasse: _readString(json['codiClasse'] ?? json['classCode']),
      alumneId: _readString(json['alumneId'] ?? json['studentLocalId']),
      alumneEtiqueta: _readString(
        json['alumneEtiqueta'] ?? json['studentAlias'],
      ),
      codiAcces: _readString(json['codiAcces'] ?? json['accessCode']),
      clientUid: _readString(json['clientUid'] ?? json['client_uid']),
      serverId: _readString(json['serverId'] ?? json['server_id']),
      syncStatus: LlibreSyncStatus.tots.contains(syncStatus)
          ? syncStatus
          : LlibreSyncStatus.pendent,
      lastSyncAt: _readString(json['lastSyncAt'] ?? json['last_sync_at']),
      syncError: _readString(json['syncError'] ?? json['sync_error']),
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
}
