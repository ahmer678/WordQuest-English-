import 'package:flutter/material.dart';

import '../data/words.dart';
import '../models/word.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../widgets/premium_upsell.dart';
import '../widgets/save_word_button.dart';

/// Smart Daily Revision (free): revises words the user got wrong or
/// has seen, up to 5 a day. Wrong answers stay in the queue.
class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  List<Word>? _words;
  int _index = 0;
  bool _revealed = false;
  int _known = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = await ProgressService.instance.revisionQueue();
    final byId = {for (final w in kAllWords) w.id: w};
    if (!mounted) return;
    setState(() {
      _words = ids.map((id) => byId[id]).whereType<Word>().toList();
    });
  }

  Future<void> _answer(bool correct) async {
    final word = _words![_index];
    await ProgressService.instance.recordAnswer(word.id, correct: correct);
    if (correct) {
      _known += 1;
      await ProgressService.instance.addScore(5);
    }
    if (!mounted) return;
    setState(() {
      _index += 1;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    return Scaffold(
      appBar: AppBar(title: const Text('🔁 Smart Daily Revision')),
      body: words == null
          ? const Center(child: CircularProgressIndicator())
          : words.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nothing to revise yet.\nTake the Daily Quiz first, '
                      'then words you miss will come here for revision.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                )
              : _index >= words.length
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('✅', style: TextStyle(fontSize: 64)),
                            const SizedBox(height: 12),
                            Text(
                              'Revision done! You knew $_known of '
                              '${words.length} words.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Words you missed will come back tomorrow.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            const PremiumUpsellCard(
                              benefit:
                                  'Free revision is 5 words a day. Premium '
                                  'gives unlimited revision so weak words '
                                  'come back until you master them.',
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Back to home'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _buildCard(words[_index], words.length),
    );
  }

  Widget _buildCard(Word word, int total) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Word ${_index + 1} of $total',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: _index / total, minHeight: 8),
          const SizedBox(height: 24),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(word.emoji, style: const TextStyle(fontSize: 100)),
          ),
          const SizedBox(height: 20),
          if (!_revealed) ...[
            const Text('Do you remember this word?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              onPressed: () => setState(() => _revealed = true),
              child: const Text('Show answer'),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(word.word,
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.bold)),
                ),
                SaveWordButton(wordId: word.id),
              ],
            ),
            Text(word.urdu,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, color: Colors.teal)),
            const SizedBox(height: 6),
            Text(word.definition, textAlign: TextAlign.center),
            Text('"${word.example}"',
                textAlign: TextAlign.center,
                style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => TtsService.instance
                  .speakWordWithExample(word.word, word.example),
              icon: const Icon(Icons.volume_up),
              label: const Text('Hear pronunciation'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                    onPressed: () => _answer(false),
                    child: const Text('Still learning'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size.fromHeight(52)),
                    onPressed: () => _answer(true),
                    child: const Text('I know it ✓',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
