import 'package:flutter/material.dart';

import '../screens/offline_required_screen.dart';
import '../services/connectivity_service.dart';
import '../services/premium_service.dart';

/// Returns true when learning may start.
/// Premium users may learn offline. Free users need internet, so ads
/// can load. If offline, the friendly offline screen is shown and the
/// user can retry after connecting.
Future<bool> ensureLearningAccess(BuildContext context) async {
  if (PremiumService.instance.isPremium) return true;
  final online = await ConnectivityService.instance.hasInternet();
  if (canAccessLearning(isPremium: false, isOnline: online)) return true;
  if (!context.mounted) return false;
  final retryOnline = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const OfflineRequiredScreen()),
  );
  return retryOnline == true;
}
