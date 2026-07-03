class SeguimentLlibre {
  const SeguimentLlibre({
    required this.llibreId,
    this.actiu = true,
    this.dataAlta = '',
  });

  final String llibreId;
  final bool actiu;
  final String dataAlta;

  SeguimentLlibre copyWith({String? llibreId, bool? actiu, String? dataAlta}) {
    return SeguimentLlibre(
      llibreId: llibreId ?? this.llibreId,
      actiu: actiu ?? this.actiu,
      dataAlta: dataAlta ?? this.dataAlta,
    );
  }

  Map<String, dynamic> toJson() {
    return {'llibreId': llibreId, 'actiu': actiu, 'dataAlta': dataAlta};
  }

  factory SeguimentLlibre.fromJson(Map<String, dynamic> json) {
    return SeguimentLlibre(
      llibreId: json['llibreId'] as String? ?? '',
      actiu: json['actiu'] as bool? ?? true,
      dataAlta: json['dataAlta'] as String? ?? '',
    );
  }
}
