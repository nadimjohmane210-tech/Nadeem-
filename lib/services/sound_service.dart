import 'package:flutter/services.dart';

class SoundService {
  SoundService._();

  static Future<void> playNotification() async {
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.lightImpact();
  }

  static Future<void> playMessage() async {
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.selectionClick();
  }

  static Future<void> playCallFeedback() async {
    await HapticFeedback.mediumImpact();
  }
}
