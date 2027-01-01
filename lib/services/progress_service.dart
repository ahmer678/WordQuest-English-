import 'package:shared_preferences/shared_preferences.dart';

/// Score + streaks, stored on the device.
class ProgressService {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  static const _kScore = 'wq_score';
  static const _kStreak = 'wq_streak';
  static const _kLastQuizDate = 'wq_last_quiz_date';
  static const _kLearned = 'wq_learned_ids';
  static const _kQuizzesDone = 'wq_quizzes_done';
  static const _kSeen = 'wq_seen_ids';
  static const _kWrong = 'wq_wrong_ids';
  static const _kSaved = 'wq_saved_ids';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _store async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<int> get score async => (await _store).getInt(_kScore) ?? 0;
  Future<int> get streak async => (await _store).getInt(_kStreak) ?? 0;
  Future<int> get quizzesDone async =>
      (await _store).getInt(_kQuizzesDone) ?? 0;
  Future<Set<String>> get learnedIds async =>
      (await _store).getStringList(_kLearned)?.toSet() ?? {};
  Future<Set<String>> get seenIds async =>
      (await _store).getStringList(_kSeen)?.toSet() ?? {};
  Future<List<String>> get wrongIds async =>
      (await _store).getStringList(_kWrong) ?? [];
  Future<List<String>> get savedIds async =>
      (await _store).getStringList(_kSaved) ?? [];

  /// Level from score: every 100 points is one level.
  static int levelForScore(int score) => score ~/ 100 + 1;
  static double levelProgress(int score) => (score % 100) / 100;

  Future<void> _addToList(String key, String id) async {
    final p = await _store;
    final ids = p.getStringList(key) ?? <String>[];
    if (!ids.contains(id)) { ids.add(id); await p.setStringList(key, ids); }
  }
  Future<void> _removeFromList(String key, String id) async {
    final p = await _store;
    final ids = p.getStringList(key) ?? <String>[];
    if (ids.remove(id)) await p.setStringList(key, ids);
  }

  /// Record a quiz/revision answer. Wrong words go to the revision
  /// queue; a correct answer removes them from it.
  Future<void> recordAnswer(String wordId, {required bool correct}) async {
    await _addToList(_kSeen, wordId);
    if (correct) {
      await _removeFromList(_kWrong, wordId);
      await markWordLearned(wordId);
    } else {
      await _addToList(_kWrong, wordId);
    }
  }

  /// Smart Daily Revision queue: wrong words first, then seen words
  /// not yet learned, then learned words for refresh. Max 5 a day.
  Future<List<String>> revisionQueue({int limit = 5}) async {
    final wrong = await wrongIds;
    final seen = await seenIds;
    final learned = await learnedIds;
    final queue = <String>[];
    void addAll(Iterable<String> ids) {
      for (final id in ids) {
        if (queue.length >= limit) return;
        if (!queue.contains(id)) queue.add(id);
      }
    }
    addAll(wrong);
    addAll(seen.where((id) => !learned.contains(id)));
    addAll(learned);
    return queue;
  }

  Future<bool> isSaved(String wordId) async =>
      (await savedIds).contains(wordId);

  /// Toggle bookmark. Returns true when the word is now saved.
  Future<bool> toggleSaved(String wordId) async {
    if (await isSaved(wordId)) {
      await _removeFromList(_kSaved, wordId);
      return false;
    }
    await _addToList(_kSaved, wordId);
    return true;
  }

  Future<void> addScore(int points) async {
    final p = await _store;
    await p.setInt(_kScore, (p.getInt(_kScore) ?? 0) + points);
  }

  Future<void> markWordLearned(String wordId) async {
    final p = await _store;
    final ids = p.getStringList(_kLearned) ?? <String>[];
    if (!ids.contains(wordId)) {
      ids.add(wordId);
      await p.setStringList(_kLearned, ids);
    }
  }

  /// Call when the daily quiz is finished. Keeps the streak alive only
  /// when quizzes happen on consecutive days.
  Future<int> completeDailyQuiz() async {
    final p = await _store;
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    final last = p.getString(_kLastQuizDate);
    int streak = p.getInt(_kStreak) ?? 0;

    if (last == todayKey) {
      // Already did today's quiz — streak unchanged.
    } else if (last != null) {
      final parts = last.split('-').map(int.parse).toList();
      final lastDate = DateTime(parts[0], parts[1], parts[2]);
      final diff = today
          .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
          .inDays;
      streak = diff == 1 ? streak + 1 : 1;
    } else {
      streak = 1;
    }
    await p.setString(_kLastQuizDate, todayKey);
    await p.setInt(_kStreak, streak);
    await p.setInt(_kQuizzesDone, (p.getInt(_kQuizzesDone) ?? 0) + 1);
    return streak;
  }
}
