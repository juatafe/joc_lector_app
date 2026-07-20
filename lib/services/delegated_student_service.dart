import '../models/delegated_student_session.dart';
import 'api_client.dart';

class DelegatedStudentService {
  const DelegatedStudentService({this.client = const ApiClient()});

  final ApiClient client;

  Future<DelegatedStudentSession> open(String studentId) async {
    final data = await client.postJson(
      '/joc_lector/api/professor/alumne/$studentId/delegated-session',
      autenticat: true,
    );
    return DelegatedStudentSession.fromJson(data);
  }

  Future<Map<String, dynamic>> home(DelegatedStudentSession session) {
    return client.postJson(
      '/joc_lector/api/professor/delegated-student/home',
      autenticat: true,
      body: {'delegated_token': session.token},
    );
  }

  Future<DelegatedStudentSession> enableAssistance(
    DelegatedStudentSession session,
  ) async {
    final data = await client.postJson(
      '/joc_lector/api/professor/delegated-student/enable-assistance',
      autenticat: true,
      body: {'delegated_token': session.token},
    );
    return session.copyWith(
      mode: '${data['mode'] ?? 'student_assistance'}',
      permissions: (data['permissions'] is List)
          ? (data['permissions'] as List).map((value) => '$value').toList()
          : const [],
    );
  }

  Future<void> close(DelegatedStudentSession session) async {
    await client.postJson(
      '/joc_lector/api/professor/delegated-student/close',
      autenticat: true,
      body: {'delegated_token': session.token},
    );
  }

  Future<Map<String, dynamic>> regenerateCode(
    String studentId, {
    String reason = '',
  }) {
    return client.postJson(
      '/joc_lector/api/professor/alumne/$studentId/regenerate-code',
      autenticat: true,
      body: {'reason': reason.trim()},
    );
  }
}
