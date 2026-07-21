class DelegatedStudentSession {
  const DelegatedStudentSession({
    required this.token,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.expiresAt,
    this.mode = 'student_preview',
    this.permissions = const [],
    this.enrollmentId = '',
    this.classId = '',
    this.centreId = '',
    this.passportId = '',
    this.readerCode = '',
    this.enrollmentActive = true,
  });

  final String token;
  final String studentId;
  final String studentName;
  final String className;
  final String expiresAt;
  final String mode;
  final List<String> permissions;
  final String enrollmentId;
  final String classId;
  final String centreId;
  final String passportId;
  final String readerCode;
  final bool enrollmentActive;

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
      enrollmentId: enrollmentId,
      classId: classId,
      centreId: centreId,
      passportId: passportId,
      readerCode: readerCode,
      enrollmentActive: enrollmentActive,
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
      enrollmentId: '${student['enrollment_id'] ?? ''}',
      classId: '${student['class_id'] ?? ''}',
      centreId: '${student['centre_id'] ?? ''}',
      passportId: '${student['passport_id'] ?? ''}',
      readerCode: '${student['reader_code'] ?? ''}',
      enrollmentActive:
          '${student['enrollment_state'] ?? 'active'}' == 'active',
    );
  }
}
