class OdooBackendState {
  const OdooBackendState({
    this.baseUrl = '',
    this.appUid = '',
    this.alumneToken = '',
    this.codiClasseActual = '',
    this.centreIdActual = '',
    this.centreNomActual = '',
    this.classeNomActual = '',
    this.codiEntradaActual = '',
    this.ultimaConnexioOk = false,
    this.ultimError = '',
  });

  final String baseUrl;
  final String appUid;
  final String alumneToken;
  final String codiClasseActual;
  final String centreIdActual;
  final String centreNomActual;
  final String classeNomActual;
  final String codiEntradaActual;
  final bool ultimaConnexioOk;
  final String ultimError;

  OdooBackendState copyWith({
    String? baseUrl,
    String? appUid,
    String? alumneToken,
    String? codiClasseActual,
    String? centreIdActual,
    String? centreNomActual,
    String? classeNomActual,
    String? codiEntradaActual,
    bool? ultimaConnexioOk,
    String? ultimError,
  }) {
    return OdooBackendState(
      baseUrl: baseUrl ?? this.baseUrl,
      appUid: appUid ?? this.appUid,
      alumneToken: alumneToken ?? this.alumneToken,
      codiClasseActual: codiClasseActual ?? this.codiClasseActual,
      centreIdActual: centreIdActual ?? this.centreIdActual,
      centreNomActual: centreNomActual ?? this.centreNomActual,
      classeNomActual: classeNomActual ?? this.classeNomActual,
      codiEntradaActual: codiEntradaActual ?? this.codiEntradaActual,
      ultimaConnexioOk: ultimaConnexioOk ?? this.ultimaConnexioOk,
      ultimError: ultimError ?? this.ultimError,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseUrl': baseUrl,
      'appUid': appUid,
      'alumneToken': alumneToken,
      'codiClasseActual': codiClasseActual,
      'centreIdActual': centreIdActual,
      'centreNomActual': centreNomActual,
      'classeNomActual': classeNomActual,
      'codiEntradaActual': codiEntradaActual,
      'ultimaConnexioOk': ultimaConnexioOk,
      'ultimError': ultimError,
    };
  }

  factory OdooBackendState.fromJson(Map<String, dynamic> json) {
    return OdooBackendState(
      baseUrl: json['baseUrl'] as String? ?? '',
      appUid: json['appUid'] as String? ?? '',
      alumneToken: json['alumneToken'] as String? ?? '',
      codiClasseActual: json['codiClasseActual'] as String? ?? '',
      centreIdActual: json['centreIdActual'] as String? ?? '',
      centreNomActual: json['centreNomActual'] as String? ?? '',
      classeNomActual: json['classeNomActual'] as String? ?? '',
      codiEntradaActual: json['codiEntradaActual'] as String? ?? '',
      ultimaConnexioOk: json['ultimaConnexioOk'] as bool? ?? false,
      ultimError: json['ultimError'] as String? ?? '',
    );
  }
}
