class NotificacioLectoraTipus {
  static const novaRessenya = 'nova_ressenya';
  static const reportIncidencia = 'report_incidencia';
}

class NotificacioLectora {
  const NotificacioLectora({
    required this.id,
    required this.tipus,
    required this.titol,
    required this.missatge,
    this.llibreId = '',
    this.dataCreacio = '',
    this.llegida = false,
  });

  final String id;
  final String tipus;
  final String titol;
  final String missatge;
  final String llibreId;
  final String dataCreacio;
  final bool llegida;

  NotificacioLectora copyWith({
    String? id,
    String? tipus,
    String? titol,
    String? missatge,
    String? llibreId,
    String? dataCreacio,
    bool? llegida,
  }) {
    return NotificacioLectora(
      id: id ?? this.id,
      tipus: tipus ?? this.tipus,
      titol: titol ?? this.titol,
      missatge: missatge ?? this.missatge,
      llibreId: llibreId ?? this.llibreId,
      dataCreacio: dataCreacio ?? this.dataCreacio,
      llegida: llegida ?? this.llegida,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipus': tipus,
      'titol': titol,
      'missatge': missatge,
      'llibreId': llibreId,
      'dataCreacio': dataCreacio,
      'llegida': llegida,
    };
  }

  factory NotificacioLectora.fromJson(Map<String, dynamic> json) {
    return NotificacioLectora(
      id: json['id'] as String? ?? '',
      tipus: json['tipus'] as String? ?? '',
      titol: json['titol'] as String? ?? '',
      missatge: json['missatge'] as String? ?? '',
      llibreId: json['llibreId'] as String? ?? '',
      dataCreacio: json['dataCreacio'] as String? ?? '',
      llegida: json['llegida'] as bool? ?? false,
    );
  }
}
