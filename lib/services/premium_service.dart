import 'package:shared_preferences/shared_preferences.dart';

/// Free / Premium structure — v1.
///
/// No payment is wired up yet. When Gerardo is ready to sell Premium,
/// this is where Google Play Billing connects: setPremium(true) after a
/// verified purchase, and the rest of the app unlocks automatically.
class PremiumService {
  PremiumService._();
  static final PremiumService instance = PremiumService._();

  static const _kPremium = 'wq_premium';

  bool _isPremium = false;
  bool get isPremium => _isPremium;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_kPremium) ?? false;
  }

  /// DEV ONLY in v1: lets Gerardo preview the Premium experience.
  /// In production this must only be called after a verified Play purchase.
  Future<void> setPremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPremium, value);
    _isPremium = value;
  }

  /// What Premium unlocks (shown on the Premium screen).
  static const List<String> premiumFeatures = [
    'All word packs — Travel, Food, Business, Sports',
    'No ads',
    'Offline mode — all words and audio on your phone',
    'Speaking practice',
    'Advanced levels and grammar quizzes',
  ];
}
