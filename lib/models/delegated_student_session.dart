class DelegatedStudentSession {
  const DelegatedStudentSession({
    required this.token,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.expiresAt,
    this.mode = 'student_preview',
    this.permissions = const [],
  });

  final String token;
  final String studentId;
  final String studentName;
  final String className;
  final String expiresAt;
  final String mode;
  final List<String> permissions;

  bool get assistanceActive => mode == 'student_assistance';

  DelegatedStudentSession copyWith({String? mode, List<String>? permissions}) {
    return DelegatedStudentSession(
      token: token,
      studentId: studentId,
      studentName: studentName,
      className: className,
      expiresAt: expiresAt,
      mode: mode ?? this.mode,
      permissions: permissions ?? this.permissions,
    );
  }

  factory DelegatedStudentSession.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? Map<String, dynamic>.from(json['student'] as Map)
        : <String, dynamic>{};
    return DelegatedStudentSession(
      token: '${json['delegated_token'] ?? ''}',
      studentId: '${student['id'] ?? ''}',
      studentName: '${student['name'] ?? ''}',
      className: '${student['class_name'] ?? ''}',
      expiresAt: '${json['date_expires'] ?? ''}',
      mode: '${json['mode'] ?? 'student_preview'}',
      permissions: (json['permissions'] is List)
          ? (json['permissions'] as List).map((value) => '$value').toList()
          : const [],
    );
  }
}
