import 'package:flutter/material.dart';

import '../data/words.dart';
import '../services/premium_service.dart';
import '../services/progress_service.dart';
import 'premium_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _score = 0;
  int _streak = 0;
  int _quizzes = 0;
  Set<String> _learned = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = ProgressService.instance;
    final score = await p.score;
    final streak = await p.streak;
    final quizzes = await p.quizzesDone;
    final learned = await p.learnedIds;
    if (!mounted) return;
    setState(() {
      _score = score;
      _streak = streak;
      _quizzes = quizzes;
      _learned = learned;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = PremiumService.instance.isPremium;
    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _row('⭐ Total score', '$_score points'),
                    const Divider(),
                    _row('🔥 Day streak', '$_streak day(s)'),
                    const Divider(),
                    _row('📝 Quizzes finished', '$_quizzes'),
                    const Divider(),
                    _row('🏆 Level',
                        '${ProgressService.levelForScore(_score)}'),
                    const Divider(),
                    _row(
                      '📚 Words learned',
                      '${_learned.length} / ${kAllWords.length}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _learned.isEmpty
                  ? 0
                  : _learned.length / kAllWords.length,
              minHeight: 10,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.star,
                  color: isPremium ? Colors.amber : Colors.grey,
                ),
                title: Text(isPremium ? 'Premium active 👑' : 'Free plan'),
                subtitle: Text(
                  isPremium
                      ? 'All packs, no ads, offline, speaking practice.'
                      : 'Premium benefits are coming in a future update.',
                ),
                trailing: isPremium
                    ? null
                    : ElevatedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PremiumScreen(),
                          ),
                        ),
                        child: const Text('Premium coming soon'),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Words you have learned',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_learned.isEmpty)
              const Text('No words yet — take the daily quiz!')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _learned.map((id) {
                  final w = kAllWords.firstWhere(
                    (x) => x.id == id,
                    orElse: () => kAllWords.first,
                  );
                  return Chip(label: Text('${w.emoji} ${w.word}'));
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
