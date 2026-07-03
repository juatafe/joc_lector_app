class CentreAdminSession {
  const CentreAdminSession({
    required this.token,
    this.centreId = '',
    this.centreNom = '',
    this.correuOficial = '',
    this.creatAt = '',
  });

  final String token;
  final String centreId;
  final String centreNom;
  final String correuOficial;
  final String creatAt;

  bool get esValida => token.trim().isNotEmpty;

  CentreAdminSession copyWith({
    String? token,
    String? centreId,
    String? centreNom,
    String? correuOficial,
    String? creatAt,
  }) {
    return CentreAdminSession(
      token: token ?? this.token,
      centreId: centreId ?? this.centreId,
      centreNom: centreNom ?? this.centreNom,
      correuOficial: correuOficial ?? this.correuOficial,
      creatAt: creatAt ?? this.creatAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'centreId': centreId,
      'centreNom': centreNom,
      'correuOficial': correuOficial,
      'creatAt': creatAt,
    };
  }

  factory CentreAdminSession.fromJson(Map<String, dynamic> json) {
    return CentreAdminSession(
      token: _readString(json['token']),
      centreId: _readString(json['centreId'] ?? json['centre_id']),
      centreNom: _readString(json['centreNom'] ?? json['centre_nom']),
      correuOficial: _readString(
        json['correuOficial'] ?? json['correu_oficial'] ?? json['email'],
      ),
      creatAt: _readString(json['creatAt'] ?? json['created_at']),
    );
  }

  static String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString();
  }
}
