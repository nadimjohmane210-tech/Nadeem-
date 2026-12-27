import 'package:flutter_test/flutter_test.dart';
import 'package:nadeem/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('NadeemApp builds', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      NadeemApp(
        initialArabic: true,
        initialThemeIndex: 1,
        initialLoggedIn: false,
        prefs: prefs,
      ),
    );

    expect(find.byType(NadeemApp), findsOneWidget);
  });
}
