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

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _store async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<int> get score async => (await _store).getInt(_kScore) ?? 0;
  Future<int> get streak async => (await _store).getInt(_kStreak) ?? 0;
  Future<int> get quizzesDone async =>
      (await _store).getInt(_kQuizzesDone) ?? 0;
  Future<Set<String>> get learnedIds async =>
      (await _store).getStringList(_kLearned)?.toSet() ?? {};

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
