import '../i18n/app_texts.dart';

class DocentCentreRol {
  static const adminCentre = 'admin_centre';
  static const docent = 'docent';

  static const tots = [adminCentre, docent];

  static String etiqueta(String rol) {
    switch (rol) {
      case adminCentre:
        return AppTexts.docentRolAdminCentre;
      case docent:
      default:
        return AppTexts.docentRolDocent;
    }
  }
}

class DocentCentre {
  const DocentCentre({
    required this.id,
    required this.centreId,
    required this.nom,
    required this.email,
    this.rol = DocentCentreRol.docent,
    this.emailValidat = false,
    this.actiu = true,
    this.dataAlta = '',
  });

  final String id;
  final String centreId;
  final String nom;
  final String email;
  final String rol;
  final bool emailValidat;
  final bool actiu;
  final String dataAlta;

  String get rolEtiqueta => DocentCentreRol.etiqueta(rol);

  DocentCentre copyWith({
    String? id,
    String? centreId,
    String? nom,
    String? email,
    String? rol,
    bool? emailValidat,
    bool? actiu,
    String? dataAlta,
  }) {
    return DocentCentre(
      id: id ?? this.id,
      centreId: centreId ?? this.centreId,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      rol: rol ?? this.rol,
      emailValidat: emailValidat ?? this.emailValidat,
      actiu: actiu ?? this.actiu,
      dataAlta: dataAlta ?? this.dataAlta,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'centreId': centreId,
      'nom': nom,
      'email': email,
      'rol': rol,
      'emailValidat': emailValidat,
      'actiu': actiu,
      'dataAlta': dataAlta,
    };
  }

  factory DocentCentre.fromJson(Map<String, dynamic> json) {
    return DocentCentre(
      id: json['id'] as String? ?? '',
      centreId: json['centreId'] as String? ?? '',
      nom: json['nom'] as String? ?? '',
      email: json['email'] as String? ?? '',
      rol: json['rol'] as String? ?? DocentCentreRol.docent,
      emailValidat: json['emailValidat'] as bool? ?? false,
      actiu: json['actiu'] as bool? ?? true,
      dataAlta: json['dataAlta'] as String? ?? '',
    );
  }
}
