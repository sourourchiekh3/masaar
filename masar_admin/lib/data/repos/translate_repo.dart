import '../supa.dart';

class TranslateRepo {
  Future<String> translate(
      String text, {
        required String from,
        required String to,
      }) async {
    final json = await api.post(
      '/translate',
      data: {
        'text': text,
        'from': from,
        'to': to,
      },
      auth: false, // ou true si tu veux protéger l’endpoint
    ) as Map<String, dynamic>;

    return (json['translated'] as String?) ?? text;
  }
}
