// Minimal smoke test: the app builds and shows the home screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordquest_english/main.dart';
import 'package:wordquest_english/screens/offline_required_screen.dart';
import 'package:wordquest_english/services/connectivity_service.dart';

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
    expect(find.text('Go Premium'), findsOneWidget);
  });
}
