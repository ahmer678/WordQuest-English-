import 'package:flutter/material.dart';

import '../services/premium_service.dart';

/// Premium upsell screen. No payment is wired in v1 — the button is a
/// placeholder that explains the next step (Google Play Billing).
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  @override
  Widget build(BuildContext context) {
    final isPremium = PremiumService.instance.isPremium;
    return Scaffold(
      appBar: AppBar(title: const Text('English Word Quest Premium')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('👑', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            const Text(
              'Unlock everything',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...PremiumService.premiumFeatures.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(child: Text(f, style: const TextStyle(fontSize: 16))),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (isPremium)
              const Text(
                'You already have Premium. Thank you! 👑',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.green),
              )
            else ...[
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Payments open when the app is on Google Play. '
                        'Premium unlocks with your Play subscription then.',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Go Premium',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
              const SizedBox(height: 12),
              // DEV ONLY: preview Premium in v1 builds.
              OutlinedButton(
                onPressed: () async {
                  await PremiumService.instance.setPremium(true);
                  if (mounted) setState(() {});
                },
                child: const Text('Preview Premium (dev only)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
