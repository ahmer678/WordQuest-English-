import 'package:flutter/material.dart';

import '../data/words.dart';
import '../services/premium_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../widgets/home_banner_ad.dart';
import '../widgets/learning_gate.dart';
import 'pack_detail_screen.dart';
import 'premium_screen.dart';
import 'quiz_screen.dart';
import 'revision_screen.dart';
import 'saved_words_screen.dart';
import '../widgets/save_word_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _score = 0;
  int _streak = 0;
  int _learned = 0;
  int _revisionDue = 0;
  int _saved = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = ProgressService.instance;
    setState(() {
      _score = 0;
      _streak = 0;
      _learned = 0;
    });
    final score = await p.score;
    final streak = await p.streak;
    final learned = await p.learnedIds;
    final revision = await p.revisionQueue();
    final saved = await p.savedIds;
    if (!mounted) return;
    setState(() {
      _score = score;
      _streak = streak;
      _learned = learned.length;
      _revisionDue = revision.length;
      _saved = saved.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wotd = wordOfTheDay(DateTime.now());
    final isPremium = PremiumService.instance.isPremium;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parluma'),
        actions: [
          if (!isPremium)
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              ),
              child: const Text(
                'Premium coming soon',
                style: TextStyle(color: Colors.amber),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const HomeBannerAd(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Score + streak row.
            Row(
              children: [
                _statCard('⭐ Score', '$_score'),
                const SizedBox(width: 12),
                _statCard('🔥 Streak', '$_streak day(s)'),
                const SizedBox(width: 12),
                _statCard('📚 Learned', '$_learned / ${kAllWords.length}'),
              ],
            ),
            const SizedBox(height: 20),
            // Daily quiz card.
            Card(
              color: Colors.deepOrange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📝 Daily Quiz',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '3 new words every day. Picture, countdown, answer — BigBean style!',
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () async {
                        final allowed = await ensureLearningAccess(context);
                        if (!allowed || !context.mounted) return;
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const QuizScreen(),
                          ),
                        );
                        _load();
                      },
                      child: const Text("Start today's quiz"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Level progress.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🏆 Level ${ProgressService.levelForScore(_score)}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: ProgressService.levelProgress(_score),
                      minHeight: 10,
                    ),
                    const SizedBox(height: 6),
                    Text(
                        '${_score % 100} / 100 points to Level ${ProgressService.levelForScore(_score) + 1}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Smart Daily Revision + Saved Words (free).
            Card(
              color: Colors.teal.shade50,
              child: ListTile(
                leading: const Text('🔁', style: TextStyle(fontSize: 28)),
                title: const Text('Smart Daily Revision',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_revisionDue == 0
                    ? 'Words you miss in quizzes will come here.'
                    : '$_revisionDue word(s) ready to revise today.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final allowed = await ensureLearningAccess(context);
                  if (!allowed || !context.mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const RevisionScreen()),
                  );
                  _load();
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Text('🔖', style: TextStyle(fontSize: 28)),
                title: const Text('Saved Words',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('$_saved word(s) saved by you.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const SavedWordsScreen()),
                  );
                  _load();
                },
              ),
            ),
            const SizedBox(height: 16),
            // Word of the day.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🌟 Word of the Day',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          wotd.emoji,
                          style: const TextStyle(fontSize: 56),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wotd.word,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                wotd.urdu,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.teal,
                                ),
                              ),
                              Text(wotd.definition),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"${wotd.example}"',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => TtsService.instance
                          .speakWordWithExample(wotd.word, wotd.example),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Hear pronunciation'),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SaveWordButton(wordId: wotd.id),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Quick packs preview.
            const Text(
              'Word packs',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...kPacks.where((p) => !p.premium).map(
                  (p) => ListTile(
                    leading: Text(p.emoji, style: const TextStyle(fontSize: 28)),
                    title: Text(p.title),
                    subtitle: Text(p.description),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final allowed = await ensureLearningAccess(context);
                      if (!allowed || !context.mounted) return;
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PackDetailScreen(pack: p),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
