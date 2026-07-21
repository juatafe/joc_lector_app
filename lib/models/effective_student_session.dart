import '../services/odoo_backend_config_service.dart';
import 'delegated_student_session.dart';

enum StudentSessionOrigin { student, teacherAssistance }

class EffectiveStudentSession {
  const EffectiveStudentSession({
    required this.token,
    required this.studentId,
    required this.origin,
    this.enrollmentId = '',
    this.classId = '',
    this.className = '',
    this.centreId = '',
    this.passportId = '',
    this.readerCode = '',
    this.expiresAt = '',
    this.permissions = const [],
    this.institutional = false,
  });

  final String token;
  final String studentId;
  final StudentSessionOrigin origin;
  final String enrollmentId;
  final String classId;
  final String className;
  final String centreId;
  final String passportId;
  final String readerCode;
  final String expiresAt;
  final List<String> permissions;
  final bool institutional;

  bool get hasEffectiveStudentAccess =>
      token.isNotEmpty && studentId.isNotEmpty;
  bool get delegated => origin == StudentSessionOrigin.teacherAssistance;

  factory EffectiveStudentSession.delegated(DelegatedStudentSession session) {
    return EffectiveStudentSession(
      token: session.token,
      studentId: session.studentId,
      enrollmentId: session.enrollmentId,
      classId: session.classId,
      className: session.className,
      centreId: session.centreId,
      passportId: session.passportId,
      readerCode: session.readerCode,
      expiresAt: session.expiresAt,
      permissions: session.permissions,
      institutional: session.enrollmentActive,
      origin: StudentSessionOrigin.teacherAssistance,
    );
  }

  static Future<EffectiveStudentSession> resolve({
    EffectiveStudentSession? delegatedSession,
  }) async {
    // L'assistència sempre té prioritat i evita consultar estat local antic.
    if (delegatedSession != null &&
        delegatedSession.hasEffectiveStudentAccess) {
      return delegatedSession;
    }
    final state = await OdooBackendConfigService.carregar();
    return EffectiveStudentSession(
      token: state.alumneToken,
      studentId: state.appUid,
      origin: StudentSessionOrigin.student,
      institutional: state.alumneToken.isNotEmpty,
    );
  }
}
