class CentreLector {
  const CentreLector({
    required this.id,
    required this.nom,
    required this.codi,
    this.poblacio = '',
    this.emailDomini = '',
    this.actiu = true,
    this.ranquingPublicActiu = false,
    this.dataCreacio = '',
  });

  final String id;
  final String nom;
  final String codi;
  final String poblacio;
  final String emailDomini;
  final bool actiu;
  final bool ranquingPublicActiu;
  final String dataCreacio;

  CentreLector copyWith({
    String? id,
    String? nom,
    String? codi,
    String? poblacio,
    String? emailDomini,
    bool? actiu,
    bool? ranquingPublicActiu,
    String? dataCreacio,
  }) {
    return CentreLector(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      codi: codi ?? this.codi,
      poblacio: poblacio ?? this.poblacio,
      emailDomini: emailDomini ?? this.emailDomini,
      actiu: actiu ?? this.actiu,
      ranquingPublicActiu: ranquingPublicActiu ?? this.ranquingPublicActiu,
      dataCreacio: dataCreacio ?? this.dataCreacio,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'codi': codi,
      'poblacio': poblacio,
      'emailDomini': emailDomini,
      'actiu': actiu,
      'ranquingPublicActiu': ranquingPublicActiu,
      'dataCreacio': dataCreacio,
    };
  }

  factory CentreLector.fromJson(Map<String, dynamic> json) {
    return CentreLector(
      id: _readString(json['id']),
      nom: _readString(json['nom'] ?? json['name']),
      codi: _readString(json['codi'] ?? json['codi_centre'] ?? json['code']),
      poblacio: _readString(
        json['poblacio'] ?? json['municipi'] ?? json['city'],
      ),
      emailDomini: _readString(json['emailDomini'] ?? json['emailDomain']),
      actiu: json.containsKey('actiu')
          ? _readBool(json['actiu'])
          : json.containsKey('active')
          ? _readBool(json['active'])
          : true,
      ranquingPublicActiu:
          json['ranquingPublicActiu'] as bool? ??
          json['publicRankingEnabled'] as bool? ??
          json['ranking_public'] as bool? ??
          false,
      dataCreacio: _readString(json['dataCreacio'] ?? json['createdAt']),
    );
  }

  static String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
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
