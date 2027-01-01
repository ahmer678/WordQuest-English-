import 'package:flutter/material.dart';

import '../data/words.dart';
import '../models/word.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../services/premium_service.dart';
import '../widgets/premium_upsell.dart';
import '../widgets/save_word_button.dart';

/// Saved Words (free): bookmarked words in one list.
class SavedWordsScreen extends StatefulWidget {
  const SavedWordsScreen({super.key});

  @override
  State<SavedWordsScreen> createState() => _SavedWordsScreenState();
}

class _SavedWordsScreenState extends State<SavedWordsScreen> {
  List<Word>? _words;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = await ProgressService.instance.savedIds;
    final byId = {for (final w in kAllWords) w.id: w};
    if (!mounted) return;
    setState(() {
      _words = ids.map((id) => byId[id]).whereType<Word>().toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    return Scaffold(
      appBar: AppBar(title: const Text('🔖 Saved Words')),
      body: words == null
          ? const Center(child: CircularProgressIndicator())
          : words.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No saved words yet.\nTap the bookmark icon on any '
                      'word to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: words.length + 1,
                    itemBuilder: (context, i) {
                      if (i == words.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: PremiumUpsellCard(
                            benefit:
                                'Free plan saves up to '
                                '${PremiumService.freeSavedWordsLimit} words '
                                '(${words.length} used). Premium saves '
                                'unlimited words.',
                          ),
                        );
                      }
                      final w = words[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: ExpansionTile(
                          leading:
                              Text(w.emoji, style: const TextStyle(fontSize: 32)),
                          title: Text(w.word,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          subtitle: Text(w.urdu),
                          trailing: SaveWordButton(wordId: w.id),
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(w.definition),
                                  const SizedBox(height: 6),
                                  Text('"${w.example}"',
                                      style: const TextStyle(
                                          fontStyle: FontStyle.italic)),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: () => TtsService.instance
                                        .speakWordWithExample(
                                            w.word, w.example),
                                    icon: const Icon(Icons.volume_up),
                                    label: const Text('Hear pronunciation'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
