import '../supa.dart';

class WorkoutsRepo {
  Future<List<Map<String, dynamic>>> list({String? q}) async {
    final json = await api.get(
      '/admin/workouts',
      query: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      },
    ) as Map<String, dynamic>;

    final data = json['data'] as List<dynamic>;
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> upsert(Map<String, dynamic> w) async {
    final json = await api.post('/admin/workouts', data: w)
    as Map<String, dynamic>;
    return Map<String, dynamic>.from(json['data'] as Map);
  }

  Future<void> delete(int id) async {
    await api.delete('/admin/workouts/$id');
  }
}
