
import '../supa.dart';
// mais garde l'enum :
enum UsersFilter { all, paid, unpaid }


class UsersRepo {
  Future<List<Map<String, dynamic>>> list(
      {UsersFilter filter = UsersFilter.all}) async {
    final json =
    await api.get('/admin/users/sub-status') as Map<String, dynamic>;
    final data = (json['data'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    if (filter == UsersFilter.all) return data;

    return data.where((r) {
      final status = (r['sub_status'] ?? 'none') as String;
      if (filter == UsersFilter.paid) {
        return status == 'active';
      } else {
        return status == 'unpaid' || status == 'expired' || status == 'none';
      }
    }).toList();
  }
  Future<Map<String, dynamic>> details(String userId) async {
    final json =
    await api.get('/admin/users/$userId/details') as Map<String, dynamic>;
    return Map<String, dynamic>.from(json);
  }
}
