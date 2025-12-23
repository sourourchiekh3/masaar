import '../supa.dart';

class SubscriptionPlansRepo {
  Future<List<Map<String, dynamic>>> listAdmin() async {
    final json = await api.get('/admin/subscription-plans') as Map;
    final data = (json['data'] as List?) ?? [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final json = await api.post('/admin/subscription-plans', data: body) as Map;
    return Map<String, dynamic>.from(json['data'] as Map);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> body) async {
    final json = await api.patch('/admin/subscription-plans/$id', data: body) as Map;
    return Map<String, dynamic>.from(json['data'] as Map);
  }

  Future<void> disable(String id) async {
    await api.delete('/admin/subscription-plans/$id');
  }
}
