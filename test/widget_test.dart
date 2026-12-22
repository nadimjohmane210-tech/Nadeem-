import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nadeem/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'NADEEM app boots into the preview shell',
    (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        child: const NadeemApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(NadeemShell), findsOneWidget);
    expect(find.text('NADEEM'), findsOneWidget);
    },
  );
}
