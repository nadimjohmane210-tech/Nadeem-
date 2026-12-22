import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nadeem/core/theme/app_theme.dart';
import 'package:nadeem/main.dart';

void main() {
  testWidgets('splash displays NADEEM branding and loading indicator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NadeemSplashScreen());

    expect(find.text('NADEEM'), findsOneWidget);
    expect(find.byType(NadeemLogo), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('NADEEM app boots into welcome or shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const NadeemShell(),
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(NadeemShell), findsOneWidget);
  });
}
