import 'dart:io';

/// Simple internet check with no extra dependency.
///
/// A DNS lookup is used because a phone can be connected to Wi-Fi with
/// no real internet. If DNS fails or times out, free learning is blocked
/// and Premium offline lessons remain available.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('one.one.one.one')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

/// Pure rule, kept separate so it can be unit tested.
bool canAccessLearning({required bool isPremium, required bool isOnline}) {
  return isPremium || isOnline;
}
