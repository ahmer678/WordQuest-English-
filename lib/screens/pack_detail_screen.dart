import 'package:flutter/material.dart';

import '../data/words.dart';
import '../models/word.dart';
import '../services/tts_service.dart';
import '../widgets/save_word_button.dart';

/// Word list for one pack. Tap a word to hear it and see its meaning.
class PackDetailScreen extends StatelessWidget {
  const PackDetailScreen({super.key, required this.pack});

  final WordPack pack;

  @override
  Widget build(BuildContext context) {
    final words = wordsForPack(pack.id);
    return Scaffold(
      appBar: AppBar(title: Text('${pack.emoji} ${pack.title}')),
      body: ListView.builder(
        itemCount: words.length,
        itemBuilder: (context, i) => _WordTile(word: words[i]),
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ExpansionTile(
        leading: Text(word.emoji, style: const TextStyle(fontSize: 32)),
        title: Text(
          word.word,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(word.urdu),
        trailing: SaveWordButton(wordId: word.id),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word.definition),
                const SizedBox(height: 6),
                Text(
                  '"${word.example}"',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => TtsService.instance
                      .speakWordWithExample(word.word, word.example),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Hear pronunciation'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
