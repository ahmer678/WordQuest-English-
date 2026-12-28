import 'package:flutter/material.dart';

import '../data/words.dart';
import '../services/premium_service.dart';
import '../widgets/learning_gate.dart';
import 'pack_detail_screen.dart';
import 'premium_screen.dart';

/// All word packs — free ones open, Premium ones show a lock.
class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isPremium = PremiumService.instance.isPremium;
    return Scaffold(
      appBar: AppBar(title: const Text('Word Packs')),
      body: ListView.builder(
        itemCount: kPacks.length,
        itemBuilder: (context, i) {
          final pack = kPacks[i];
          final locked = pack.premium && !isPremium;
          final count = locked ? 0 : wordsForPack(pack.id).length;
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: Text(pack.emoji, style: const TextStyle(fontSize: 32)),
              title: Text(pack.title),
              subtitle: Text(
                locked ? '${pack.description} (Locked)' : pack.description,
              ),
              trailing: locked
                  ? const Icon(Icons.lock, color: Colors.amber)
                  : Text('$count words'),
              onTap: () async {
                if (locked) {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PremiumScreen(),
                    ),
                  );
                } else {
                  final allowed = await ensureLearningAccess(context);
                  if (!allowed || !context.mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PackDetailScreen(pack: pack),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
