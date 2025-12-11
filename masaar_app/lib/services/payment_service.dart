// lib/services/payment_service.dart
import '../backend/backend.dart';

/// Service de paiement côté Flutter.
/// Ne parle PAS directement à PayTabs, il passe toujours par ton backend.
class PaymentService {
  List<Map<String, dynamic>>? _cachedPlans;

  Future<void> _ensurePlansLoaded() async {
    if (_cachedPlans == null) {
      _cachedPlans = await Backend.plans(); // GET /plans
    }
  }

  /// Trouve le plan backend correspondant à la clé "monthly" | "threeMonths" | ...
  Future<Map<String, dynamic>> _findPlanForKey(String planKey) async {
    await _ensurePlansLoaded();
    final plans = _cachedPlans!;

    int durationMonths;
    switch (planKey) {
      case 'monthly':
        durationMonths = 1;
        break;
      case 'threeMonths':
        durationMonths = 3;
        break;
      case 'sixMonths':
        durationMonths = 6;
        break;
      case 'yearly':
        durationMonths = 12;
        break;
      default:
        throw Exception('Unknown plan key: $planKey');
    }

    try {
      // selon ton entity: durationMonths (camelCase) dans la réponse
      return plans.firstWhere((p) =>
      p['durationMonths'] == durationMonths ||
          p['duration_months'] == durationMonths);
    } catch (_) {
      throw Exception(
        'Aucun plan dans le backend pour $planKey (duration=$durationMonths). '
            'Vérifie les lignes de table subscription_plans.',
      );
    }
  }

  /// Lance le checkout PayTabs via ton backend et retourne l’URL à ouvrir.
  ///
  /// `method`, `allowWhatsapp`, `whatsappNumber`, `userId` ne sont pas
  /// utilisés pour PayTabs ici (le backend connaît déjà l’utilisateur via JWT),
  /// mais on garde la signature pour que PaywallPage n’ait pas besoin de changer.
  Future<String> startCheckout({
    required String plan,
    required String method,
    required bool allowWhatsapp,
    required String whatsappNumber,
    required String userId,
  }) async {
    // 1) Récupérer le plan côté backend
    final planObj = await _findPlanForKey(plan);
    final String planId = planObj['id'] as String;

    // 2) Créer une subscription (status = unpaid)
    final sub = await Backend.createSubscription(planId);
    final String subId = sub['id'] as String;

    // 3) Demander au backend de créer la page PayTabs
    final checkoutResult = await Backend.checkout(subId);
    final String paymentUrl = checkoutResult.paymentUrl;

    return paymentUrl;
  }
}
