// Smoke test: the app opens on the login screen in Arabic and can switch
// to English (NFR-07). Firebase is not needed for this test.
import 'package:flutter_test/flutter_test.dart';

import 'package:watheera/main.dart';

void main() {
  testWidgets('App opens on the login screen and switches language',
      (WidgetTester tester) async {
    // The splash animation is skipped so the test opens on the login screen.
    await tester.pumpWidget(const WatheeraApp(showSplash: false));

    expect(find.text('وثيرة'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('WATHEERA'), findsOneWidget);
    expect(find.text('Log in'), findsWidgets);
  });
}
