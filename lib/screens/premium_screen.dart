import 'package:flutter/material.dart';

import '../services/premium_service.dart';

/// Rebuild trigger after transient CI failures.
/// Premium is not available to buy yet. This screen only previews the
/// planned benefits and must not imply that a purchase can be made.
class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isPremium = PremiumService.instance.isPremium;
    return Scaffold(
      appBar: AppBar(title: const Text('Parluma Premium')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            '👑',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 12),
          const Text(
            'Premium coming soon',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Premium is not available to buy yet. Planned price: '
            'USD 2.99 for adults and kids together, when it launches. '
            'No payment can be taken in this version.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          ...PremiumService.premiumFeatures.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: Colors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (isPremium)
            const Text(
              'Premium is already active on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.green),
            )
          else
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Premium coming soon',
                style: TextStyle(fontSize: 18),
              ),
            ),
        ],
      ),
    );
  }
}
