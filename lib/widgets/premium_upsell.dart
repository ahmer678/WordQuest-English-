import 'package:flutter/material.dart';

import '../screens/premium_screen.dart';
import '../services/premium_service.dart';

/// Honest premium upsell shown at natural limit moments only
/// (revision done, saved-words limit, offline, AI locked).
/// Premium is not buyable yet, so this never implies a purchase.
class PremiumUpsellCard extends StatelessWidget {
  const PremiumUpsellCard({super.key, required this.benefit});

  final String benefit;

  @override
  Widget build(BuildContext context) {
    if (PremiumService.instance.isPremium) return const SizedBox.shrink();
    return Card(
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('👑 Parluma Premium (coming soon)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(benefit),
            const SizedBox(height: 6),
            const Text(
              'Planned price USD 2.99. Premium removes limits and adds '
              'offline learning, no ads and AI speaking practice.',
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              ),
              child: const Text('See Premium benefits'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for the saved-words free limit.
Future<void> showSavedLimitDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('🔖 Saved Words limit reached'),
      content: const Text(
        'Free plan saves up to ${PremiumService.freeSavedWordsLimit} words. '
        'Premium (coming soon, planned USD 2.99) removes this limit and '
        'adds offline learning, no ads and AI speaking practice.\n\n'
        'Tip: remove a saved word to save a new one.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Keep free plan'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PremiumScreen()),
            );
          },
          child: const Text('See Premium'),
        ),
      ],
    ),
  );
}
