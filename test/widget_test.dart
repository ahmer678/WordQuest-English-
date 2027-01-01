// Minimal smoke test: the app builds and shows the home screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordquest_english/main.dart';
import 'package:wordquest_english/screens/offline_required_screen.dart';
import 'package:wordquest_english/screens/premium_screen.dart';
import 'package:wordquest_english/services/connectivity_service.dart';
import 'package:wordquest_english/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Parluma home screen renders', (tester) async {
    await tester.pumpWidget(const WordQuestApp());
    await tester.pumpAndSettle();
    expect(find.text('Parluma'), findsWidgets);
    expect(find.text("Start today's quiz"), findsOneWidget);
    // Word of the Day is below the fold in the test window; it is built
    // but offstage, so do not skip offstage widgets.
    expect(
      find.text('🌟 Word of the Day', skipOffstage: false),
      findsOneWidget,
    );
  });

  test('offline learning is premium only', () {
    expect(canAccessLearning(isPremium: false, isOnline: false), isFalse);
    expect(canAccessLearning(isPremium: false, isOnline: true), isTrue);
    expect(canAccessLearning(isPremium: true, isOnline: false), isTrue);
  });

  testWidgets('offline screen explains free internet rule', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OfflineRequiredScreen()),
    );
    expect(find.text('Internet required for free version'), findsOneWidget);
    expect(find.text('Check again'), findsOneWidget);
    expect(find.text('Premium coming soon'), findsOneWidget);
  });

  testWidgets('premium screen is honest coming soon', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PremiumScreen()));
    expect(find.text('Premium coming soon'), findsWidgets);
    expect(find.text('Offline lessons, learn without internet'), findsOneWidget);
    expect(find.text('AI speaking practice by voice note'), findsOneWidget);
    expect(find.text('Go Premium'), findsNothing);
    expect(find.text('Preview Premium (dev only)'), findsNothing);
  });

  test('revision queue puts wrong words first, correct removes', () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressService.instance;
    await p.recordAnswer('acorn', correct: false);
    await p.recordAnswer('owl', correct: true);
    var queue = await p.revisionQueue();
    expect(queue.first, 'acorn');
    await p.recordAnswer('acorn', correct: true);
    queue = await p.revisionQueue();
    expect(await p.wrongIds, isEmpty);
  });

  test('saved words toggle', () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressService.instance;
    expect(await p.toggleSaved('fox'), isTrue);
    expect(await p.isSaved('fox'), isTrue);
    expect(await p.toggleSaved('fox'), isFalse);
    expect(await p.savedIds, isEmpty);
  });

  test('levels from score', () {
    expect(ProgressService.levelForScore(0), 1);
    expect(ProgressService.levelForScore(250), 3);
    expect(ProgressService.levelProgress(250), 0.5);
  });
}
