import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nadeem/main.dart';

void main() {
  testWidgets('NADEEM app boots into welcome or shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: NadeemApp()));
    await tester.pump();
    expect(find.text('NADEEM'), findsWidgets);
  });
}
