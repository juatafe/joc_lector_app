class DocentSession {
  const DocentSession({
    required this.accessToken,
    this.docentId,
    this.centreId,
    required this.email,
    this.rol = 'docent',
    this.dataLogin = '',
  });

  final String accessToken;
  final int? docentId;
  final int? centreId;
  final String email;
  final String rol;
  final String dataLogin;

  String get token => accessToken;

  bool get esValida => email.trim().isNotEmpty && accessToken.trim().isNotEmpty;

  DocentSession copyWith({
    String? accessToken,
    int? docentId,
    int? centreId,
    String? email,
    String? rol,
    String? dataLogin,
  }) {
    return DocentSession(
      accessToken: accessToken ?? this.accessToken,
      docentId: docentId ?? this.docentId,
      centreId: centreId ?? this.centreId,
      email: email ?? this.email,
      rol: rol ?? this.rol,
      dataLogin: dataLogin ?? this.dataLogin,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'docentId': docentId,
      'centreId': centreId,
      'email': email,
      'rol': rol,
      'dataLogin': dataLogin,
    };
  }

  factory DocentSession.fromJson(Map<String, dynamic> json) {
    return DocentSession(
      accessToken:
          json['accessToken'] as String? ?? json['token'] as String? ?? '',
      docentId: json['docentId'] as int?,
      centreId: json['centreId'] as int?,
      email: json['email'] as String? ?? '',
      rol: json['rol'] as String? ?? 'docent',
      dataLogin:
          json['dataLogin'] as String? ?? json['dataInici'] as String? ?? '',
    );
  }
}
