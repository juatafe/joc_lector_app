class AlumneClasse {
  const AlumneClasse({
    required this.ordre,
    required this.idLlista,
    required this.animal,
    required this.codiAcces,
    this.actiu = false,
    this.dataActivacio = '',
  });

  final int ordre;
  final String idLlista;
  final String animal;
  final String codiAcces;
  final bool actiu;
  final String dataActivacio;

  String get etiqueta => '$animal ${ordre.toString().padLeft(2, '0')}';

  AlumneClasse copyWith({
    int? ordre,
    String? idLlista,
    String? animal,
    String? codiAcces,
    bool? actiu,
    String? dataActivacio,
  }) {
    return AlumneClasse(
      ordre: ordre ?? this.ordre,
      idLlista: idLlista ?? this.idLlista,
      animal: animal ?? this.animal,
      codiAcces: codiAcces ?? this.codiAcces,
      actiu: actiu ?? this.actiu,
      dataActivacio: dataActivacio ?? this.dataActivacio,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ordre': ordre,
      'idLlista': idLlista,
      'animal': animal,
      'codiAcces': codiAcces,
      'actiu': actiu,
      'dataActivacio': dataActivacio,
    };
  }

  factory AlumneClasse.fromJson(Map<String, dynamic> json) {
    return AlumneClasse(
      ordre: _readInt(json['ordre']),
      idLlista: _readString(
        json['idLlista'] ?? json['studentLocalId'] ?? json['id'],
      ),
      animal: _readString(
        json['animal'] ?? json['alias'] ?? json['nom_visible'],
      ),
      codiAcces: _readString(
        json['codiAcces'] ??
            json['accessCode'] ??
            json['codi_alumne'] ??
            json['student_code'] ??
            json['app_uid'],
      ),
      actiu: _readBool(json['actiu'] ?? json['active']),
      dataActivacio: _readString(json['dataActivacio'] ?? json['activatedAt']),
    );
  }
}

class ClasseLectora {
  const ClasseLectora({
    required this.nom,
    required this.curs,
    required this.codi,
    required this.dataCreacio,
    this.alumnes = const [],
    this.centreId = '',
    this.docentId = '',
    this.docentEmail = '',
    this.serverId = '',
    this.alumneCount,
  });

  final String nom;
  final String curs;
  final String codi;
  final String dataCreacio;
  final List<AlumneClasse> alumnes;
  final String centreId;
  final String docentId;
  final String docentEmail;
  final String serverId;
  final int? alumneCount;

  int get totalAlumnes => alumneCount ?? alumnes.length;

  ClasseLectora copyWith({
    String? nom,
    String? curs,
    String? codi,
    String? dataCreacio,
    List<AlumneClasse>? alumnes,
    String? centreId,
    String? docentId,
    String? docentEmail,
    String? serverId,
    int? alumneCount,
  }) {
    return ClasseLectora(
      nom: nom ?? this.nom,
      curs: curs ?? this.curs,
      codi: codi ?? this.codi,
      dataCreacio: dataCreacio ?? this.dataCreacio,
      alumnes: alumnes ?? this.alumnes,
      centreId: centreId ?? this.centreId,
      docentId: docentId ?? this.docentId,
      docentEmail: docentEmail ?? this.docentEmail,
      serverId: serverId ?? this.serverId,
      alumneCount: alumneCount ?? this.alumneCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'curs': curs,
      'codi': codi,
      'dataCreacio': dataCreacio,
      'alumnes': alumnes.map((alumne) => alumne.toJson()).toList(),
      'centreId': centreId,
      'docentId': docentId,
      'docentEmail': docentEmail,
      'serverId': serverId,
      'alumneCount': alumneCount,
    };
  }

  factory ClasseLectora.fromJson(Map<String, dynamic> json) {
    final alumnesRaw = json['alumnes'];
    final alumnes = <AlumneClasse>[];

    if (alumnesRaw is List) {
      for (final item in alumnesRaw) {
        if (item is Map) {
          alumnes.add(AlumneClasse.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return ClasseLectora(
      nom: _readString(json['nom'] ?? json['name']),
      curs: _readString(
        json['curs'] ??
            json['curs_grup'] ??
            json['curs_academic'] ??
            json['nivell'] ??
            json['course'],
      ),
      codi: _readString(
        json['codi'] ??
            json['classCode'] ??
            json['access_code'] ??
            json['codi_acces'],
      ),
      dataCreacio: _readString(json['dataCreacio'] ?? json['createdAt']),
      alumnes: alumnes,
      centreId: _readString(
        json['centreId'] ?? json['centerId'] ?? _centreId(json['centre']),
      ),
      docentId: _readString(json['docentId'] ?? json['teacherId']),
      docentEmail: _readString(json['docentEmail'] ?? json['teacherEmail']),
      serverId: _readString(
        json['serverId'] ??
            json['server_id'] ??
            json['classe_id'] ??
            json['id'],
      ),
      alumneCount: _readNullableInt(
        json['alumneCount'] ?? json['alumne_count'] ?? json['students_count'],
      ),
    );
  }
}

String _centreId(dynamic value) {
  if (value is Map) {
    return _readString(value['id']);
  }

  return '';
}

String _readString(dynamic value) {
  if (value == null) {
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
    return int.tryParse(value) ?? 0;
  }

  return 0;
}

int? _readNullableInt(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  if (value is double) {
    return value.toInt();
  }

  if (value is String) {
    return int.tryParse(value);
  }

  return null;
}

bool _readBool(dynamic value) {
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
