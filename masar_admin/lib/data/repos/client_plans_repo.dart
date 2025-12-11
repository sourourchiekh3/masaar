// lib/data/repos/client_plans_repo.dart
import '../supa.dart';

class ClientPlansRepo {
  Future<void> assignToUser({
    required String userId,
    required int planId,
    required DateTime startAt,
    String type = 'workout', // 👈 par défaut un plan coach = workout
  }) async {
    await api.post(
      '/admin/users/$userId/client-plans',
      data: {
        'planId': planId,
        'startAt': startAt.toIso8601String(),
        'type': type, // 👈 important
      },
    );
  }
}
