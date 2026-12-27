import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
    };

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      // تأكد من استيراد ملف التطبيق الرئيسي وتغيير NadeemApp إذا كان اسمه مختلفاً
      // وإذا كان المشروع يعتمد على Riverpod فاستخدم: ProviderScope(child: NadeemApp())
      runApp(const NadeemApp());
    } catch (e, stack) {
      runApp(_CrashDiagnosticApp(error: e, stack: stack, stage: 'Startup'));
    }
  }, (Object error, StackTrace stack) {
    runApp(_CrashDiagnosticApp(error: error, stack: stack, stage: 'Zone'));
  });
}

class _CrashDiagnosticApp extends StatelessWidget {
  final Object error;
  final StackTrace stack;
  final String stage;

  const _CrashDiagnosticApp({
    required this.error,
    required this.stack,
    required this.stage,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF3FAFA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF008B94),
          foregroundColor: Colors.white,
          title: Text('NADEEM Crash ($stage)'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: SelectableText(
                '$error\n\n$stack',
                style: const TextStyle(
                  color: Color(0xFF8B0000),
                  fontSize: 12.5,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
