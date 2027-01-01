import 'package:flutter/material.dart';

import '../data/words.dart';
import '../services/ai_config.dart';
import '../services/premium_service.dart';
import '../services/tts_service.dart';
import 'premium_screen.dart';

/// Speaking practice — Premium feature in v1.
///
/// The app speaks the word slowly; the learner repeats it out loud and
/// marks it practised. Automatic pronunciation scoring (speech-to-text)
/// is a v2 feature — this screen is the structure for it.
class SpeakingScreen extends StatefulWidget {
  const SpeakingScreen({super.key});

  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  int _index = 0;
  final Set<String> _practised = {};

  @override
  Widget build(BuildContext context) {
    final isPremium = PremiumService.instance.isPremium;
    if (!isPremium) {
      return Scaffold(
        appBar: AppBar(title: const Text('Speaking Practice')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, size: 64, color: Colors.amber),
                const SizedBox(height: 16),
                const Text(
                  'AI speaking practice is coming soon with Premium '
                  '(planned USD 2.99, with offline and no ads).',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  AiConfig.isConfigured
                      ? 'AI voice-note feedback is being prepared.'
                      : 'You will send a voice note and get AI feedback. '
                          'This is not live yet, no recording is sent anywhere.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PremiumScreen(),
                    ),
                  ),
                  child: const Text('Premium coming soon'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final word = kAllWords[_index];
    final done = _practised.contains(word.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Speaking Practice')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Word ${_index + 1} of ${kAllWords.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Text(
              word.emoji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 100),
            ),
            const SizedBox(height: 8),
            Text(
              word.word,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              word.urdu,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: Colors.teal),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  TtsService.instance.speakWordWithExample(word.word, word.example),
              icon: const Icon(Icons.volume_up),
              label: const Text('Listen — then say it out loud'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _practised.add(word.id)),
              icon: Icon(
                done ? Icons.check_circle : Icons.mic,
                color: done ? Colors.green : null,
              ),
              label: Text(done ? 'Practised ✓' : 'I said it!'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _index > 0
                        ? () => setState(() => _index -= 1)
                        : null,
                    child: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _index + 1 < kAllWords.length
                        ? () => setState(() => _index += 1)
                        : null,
                    child: const Text('Next word'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Practised: ${_practised.length} word(s) this session',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
