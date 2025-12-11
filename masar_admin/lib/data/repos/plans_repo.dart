import '../supa.dart';

class PlansRepo {
  Future<List<Map<String, dynamic>>> list() async {
    final json = await api.get('/admin/coach-plans') as Map<String, dynamic>;
    final data = json['data'] as List<dynamic>;
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> upsertPlan(Map<String, dynamic> plan) async {
    final json =
    await api.post('/admin/coach-plans', data: plan) as Map<String, dynamic>;
    return Map<String, dynamic>.from(json['data'] as Map);
  }

  Future<List<Map<String, dynamic>>> dayItems(
      int planId, int dayIndex) async {
    final json = await api.get(
      '/admin/coach-plans/$planId/day/$dayIndex',
    ) as Map<String, dynamic>;
    final data = json['data'] as List<dynamic>;
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> addItem({
    required int planId,
    required int dayIndex,
    required String type, // 'meal' | 'workout'
    required int refId,
    required int orderIndex,
  }) async {
    await api.post(
      '/admin/coach-plans/$planId/day/$dayIndex/items',
      data: {
        'type': type,
        'ref_id': refId,
        'order_index': orderIndex,
      },
    );
  }

  Future<void> deleteItem(int itemId) async {
    await api.delete('/admin/coach-plan-items/$itemId');
  }

  Future<void> reorderDay(
      int planId, int dayIndex, List<int> itemIdsInOrder) async {
    await api.post(
      '/admin/coach-plan-items/reorder',
      data: {
        'plan_id': planId,
        'day_index': dayIndex,
        'ids': itemIdsInOrder,
      },
    );
  }

  // Utilisé par PlanEditPage pour afficher le titre des meals
  Future<Map<int, String>> mealTitles(List<int> ids) async {
    if (ids.isEmpty) return {};
    final json = await api.get(
      '/admin/meals',
      query: {'ids': ids.join(',')},
    ) as Map<String, dynamic>;
    final list = json['data'] as List<dynamic>;
    final map = <int, String>{};
    for (final e in list) {
      final m = e as Map;
      map[m['id'] as int] = (m['title'] as String?) ?? '';
    }
    return map;
  }

  // Utilisé par PlanEditPage pour afficher le titre des workouts
  Future<Map<int, String>> workoutTitles(List<int> ids) async {
    if (ids.isEmpty) return {};
    final json = await api.get(
      '/admin/workouts',
      query: {'ids': ids.join(',')},
    ) as Map<String, dynamic>;
    final list = json['data'] as List<dynamic>;
    final map = <int, String>{};
    for (final e in list) {
      final w = e as Map;
      final title = (w['title'] as String?) ?? '';
      final level = (w['level'] as String?) ?? '';
      map[w['id'] as int] =
      level.isEmpty ? title : '$title ($level)';
    }
    return map;
  }
}
