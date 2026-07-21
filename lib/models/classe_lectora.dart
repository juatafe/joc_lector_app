class AlumneClasse {
  const AlumneClasse({
    required this.ordre,
    required this.idLlista,
    required this.animal,
    required this.codiAcces,
    this.actiu = false,
    this.dataActivacio = '',
    this.serverId = '',
    this.matriculaId = '',
  });

  final int ordre;
  final String idLlista;
  final String animal;
  final String codiAcces;
  final bool actiu;
  final String dataActivacio;
  final String serverId;
  final String matriculaId;

  String get ordreText => ordre > 0 ? ordre.toString().padLeft(2, '0') : '';

  String get usuariApp {
    final id = idLlista.trim().toLowerCase();
    final alias = _normalitzarUsuari(animal);

    if (id.isNotEmpty && alias.isNotEmpty) {
      return '$id-$alias';
    }

    return id.isNotEmpty ? id : alias;
  }

  String get etiqueta {
    final alias = animal.trim();
    final id = idLlista.trim();

    if (alias.isNotEmpty && id.isNotEmpty) {
      return '$alias · $id';
    }

    return alias.isNotEmpty ? alias : id;
  }

  AlumneClasse copyWith({
    int? ordre,
    String? idLlista,
    String? animal,
    String? codiAcces,
    bool? actiu,
    String? dataActivacio,
    String? serverId,
    String? matriculaId,
  }) {
    return AlumneClasse(
      ordre: ordre ?? this.ordre,
      idLlista: idLlista ?? this.idLlista,
      animal: animal ?? this.animal,
      codiAcces: codiAcces ?? this.codiAcces,
      actiu: actiu ?? this.actiu,
      dataActivacio: dataActivacio ?? this.dataActivacio,
      serverId: serverId ?? this.serverId,
      matriculaId: matriculaId ?? this.matriculaId,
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
      'serverId': serverId,
      'matriculaId': matriculaId,
    };
  }

  factory AlumneClasse.fromJson(Map<String, dynamic> json) {
    final name = _readString(
      json['name'] ?? json['usuari'] ?? json['nom_visible'] ?? json['alias'],
    );
    final ordre = _readInt(json['ordre'] ?? json['order'] ?? json['position']);
    final idLlista = _readString(
      json['idLlista'] ??
          json['studentLocalId'] ??
          json['student_id'] ??
          json['id_llista'],
    );
    final animal = _readString(json['animal'] ?? json['alias_lector']);

    return AlumneClasse(
      ordre: ordre > 0 ? ordre : _ordreDesDeText(idLlista, name),
      idLlista: idLlista.isNotEmpty ? idLlista : _idDesDeText(name),
      animal: animal.isNotEmpty ? animal : _aliasDesDeText(name),
      codiAcces: _readString(
        json['codiAcces'] ??
            json['accessCode'] ??
            json['codi_alumne'] ??
            json['student_code'] ??
            json['app_uid'],
      ),
      actiu: _readBool(json['actiu'] ?? json['active']),
      dataActivacio: _readString(json['dataActivacio'] ?? json['activatedAt']),
      serverId: _readString(json['server_id'] ?? json['serverId']),
      matriculaId: _readString(json['matricula_id'] ?? json['enrollment_id']),
    );
  }
}

String _idDesDeText(String text) {
  final net = text.trim();
  final match = RegExp(
    r'\bid\s*0*(\d+)\b',
    caseSensitive: false,
  ).firstMatch(net.replaceAll('-', ' '));

  if (match == null) {
    return '';
  }

  final numero = int.tryParse(match.group(1) ?? '');
  if (numero == null) {
    return '';
  }

  return 'id${numero.toString().padLeft(2, '0')}';
}

int _ordreDesDeText(String idLlista, String name) {
  final id = idLlista.trim().isNotEmpty ? idLlista : _idDesDeText(name);
  final match = RegExp(r'(\d+)').firstMatch(id);

  if (match == null) {
    return 0;
  }

  return int.tryParse(match.group(1) ?? '') ?? 0;
}

String _aliasDesDeText(String text) {
  var net = text.trim();

  if (net.isEmpty) {
    return '';
  }

  net = net.replaceAll(RegExp(r'\bid\s*0*\d+\b', caseSensitive: false), '');
  net = net.replaceAll(RegExp(r'[-·]+'), ' ');
  net = net.replaceAll(RegExp(r'\s+'), ' ').trim();

  if (net.isEmpty) {
    return '';
  }

  return net
      .split(' ')
      .map((part) {
        if (part.isEmpty) return part;
        return part[0].toUpperCase() + part.substring(1).toLowerCase();
      })
      .join(' ');
}

String _normalitzarUsuari(String text) {
  const accents = {
    'à': 'a',
    'á': 'a',
    'è': 'e',
    'é': 'e',
    'í': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  var resultat = text.trim().toLowerCase();

  accents.forEach((origen, desti) {
    resultat = resultat.replaceAll(origen, desti);
  });

  return resultat
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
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
    this.clientUid = '',
    this.syncState = 'confirmed',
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
  final String clientUid;
  final String syncState;

  bool get pendentSincronitzacio =>
      serverId.isEmpty && (syncState == 'pending' || syncState == 'error');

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
    String? clientUid,
    String? syncState,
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
      clientUid: clientUid ?? this.clientUid,
      syncState: syncState ?? this.syncState,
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
      'clientUid': clientUid,
      'syncState': syncState,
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
      clientUid: _readString(json['clientUid'] ?? json['client_uid']),
      syncState: _readString(json['syncState'] ?? json['sync_state']).isEmpty
          ? 'confirmed'
          : _readString(json['syncState'] ?? json['sync_state']),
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
