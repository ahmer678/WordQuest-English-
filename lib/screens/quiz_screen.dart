import 'dart:async';
import 'dart:math' show Random;

import 'package:flutter/material.dart';

import '../data/words.dart';
import '../models/word.dart';
import '../services/ads_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';

/// BigBean-style daily quiz: picture + "What's this called?" + 3-2-1
/// countdown, then pick the answer. 3 words per day.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

enum _Phase { countdown, choose, answered, done }

class _QuizScreenState extends State<QuizScreen> {
  late final List<Word> _words;
  int _index = 0;
  int _count = 3;
  _Phase _phase = _Phase.countdown;
  List<Word> _options = [];
  String? _pickedId;
  int _score = 0;
  int _correct = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _words = dailyQuizWords(DateTime.now());
    AdsService.instance.preloadInterstitial();
    _startWord();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Word get _current => _words[_index];

  void _startWord() {
    _phase = _Phase.countdown;
    _count = 3;
    _pickedId = null;
    // Two distractors from other words, shuffled with the answer.
    final others = List<Word>.from(kAllWords)
      ..removeWhere((w) => w.id == _current.id)
      ..shuffle(Random());
    _options = [...others.take(2), _current]..shuffle(Random());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _count -= 1;
        if (_count <= 0) {
          t.cancel();
          _phase = _Phase.choose;
        }
      });
    });
  }

  void _pick(Word picked) {
    if (_phase != _Phase.choose) return;
    final correct = picked.id == _current.id;
    setState(() {
      _pickedId = picked.id;
      _phase = _Phase.answered;
    });
    ProgressService.instance.recordAnswer(_current.id, correct: correct);
    if (correct) {
      _score += 10;
      _correct += 1;
      ProgressService.instance.addScore(10);
    }
    // Speak the answer out loud (BigBean style).
    TtsService.instance.speakWordWithExample(_current.word, _current.example);
  }

  Future<void> _next() async {
    if (_index + 1 < _words.length) {
      setState(() => _index += 1);
      _startWord();
    } else {
      final streak = await ProgressService.instance.completeDailyQuiz();
      if (!mounted) return;
      setState(() {
        _phase = _Phase.done;
        _streakAfter = streak;
      });
    }
  }

  int? _streakAfter;

  @override
  Widget build(BuildContext context) {
    if (_phase == _Phase.done) return _buildDone();
    final word = _current;
    return Scaffold(
      appBar: AppBar(
        title: Text('Daily Quiz — ${_index + 1} of ${_words.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Picture.
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(word.emoji, style: const TextStyle(fontSize: 110)),
            ),
            const SizedBox(height: 24),
            const Text(
              "What's this called?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_phase == _Phase.countdown)
              Text(
                '$_count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              )
            else if (_phase == _Phase.choose)
              ..._options.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton(
                    onPressed: () => _pick(o),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(o.word, style: const TextStyle(fontSize: 20)),
                  ),
                ),
              )
            else
              _buildAnswer(word),
            const Spacer(),
            if (_phase == _Phase.answered)
              ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _index + 1 < _words.length ? 'Next word' : 'Finish quiz',
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Score: $_score',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswer(Word word) {
    final wasCorrect = _pickedId == word.id;
    return Column(
      children: [
        Icon(
          wasCorrect ? Icons.check_circle : Icons.cancel,
          size: 56,
          color: wasCorrect ? Colors.green : Colors.red,
        ),
        const SizedBox(height: 8),
        Text(
          word.word,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        Text(
          word.urdu,
          style: const TextStyle(fontSize: 22, color: Colors.teal),
        ),
        const SizedBox(height: 8),
        Text(word.definition, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(
          '"${word.example}"',
          textAlign: TextAlign.center,
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () =>
              TtsService.instance.speakWordWithExample(word.word, word.example),
          icon: const Icon(Icons.volume_up),
          label: const Text('Hear it again'),
        ),
      ],
    );
  }

  Widget _buildDone() {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz complete!')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              Text(
                'You got $_correct of ${_words.length} right!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Score earned: $_score points'),
              if (_streakAfter != null)
                Text('🔥 Streak: $_streakAfter day(s) in a row!'),
              const SizedBox(height: 24),
              const Text(
                'Come back tomorrow for 3 new words.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await AdsService.instance
                      .maybeShowInterstitialAfterQuiz();
                  if (!mounted) return;
                  Navigator.of(context).pop();
                },
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
