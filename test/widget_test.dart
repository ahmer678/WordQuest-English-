// Minimal smoke test: the app builds and shows the home screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:wordquest_english/main.dart';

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
}
