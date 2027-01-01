import 'package:flutter/material.dart';

import '../services/connectivity_service.dart';
import 'premium_screen.dart';

/// Shown to free users when they try to start learning offline.
/// Score, streak and saved data are not touched.
class OfflineRequiredScreen extends StatefulWidget {
  const OfflineRequiredScreen({super.key});

  @override
  State<OfflineRequiredScreen> createState() => _OfflineRequiredScreenState();
}

class _OfflineRequiredScreenState extends State<OfflineRequiredScreen> {
  bool _checking = false;

  Future<void> _retry() async {
    setState(() => _checking = true);
    final online = await ConnectivityService.instance.hasInternet();
    if (!mounted) return;
    setState(() => _checking = false);
    if (online) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Still offline. Please connect and try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Internet required')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.wifi_off, size: 72, color: Colors.deepOrange),
            const SizedBox(height: 20),
            const Text(
              'Internet required for free version',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Connect to internet to continue with ads. Premium (coming '
              'soon, planned USD 2.99) adds offline lessons and no ads.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _checking ? null : _retry,
              child: Text(_checking ? 'Checking...' : 'Check again'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              ),
              child: const Text('Premium coming soon'),
            ),
          ],
        ),
      ),
    );
  }
}
