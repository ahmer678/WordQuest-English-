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

  /// Free plan limits. Premium removes them. Adult app only,
  /// no Kids Mode in this build.
  static const int freeSavedWordsLimit = 10;
  static const int freeRevisionPerDay = 5;
  static const String plannedPrice = 'USD 2.99';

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

  /// Planned Premium benefits shown as coming soon. Premium is not
  /// available to buy yet, so these must not be presented as unlocked.
  static const List<String> premiumFeatures = [
    'Offline lessons, learn without internet',
    'No ads',
    'AI speaking practice by voice note',
    'IELTS speaking mock by voice note',
    'Greek course in Urdu and Hindi',
    'All word packs, Travel, Food, Business, Sports',
    'Unlimited saved words and daily revision',
  ];
}
