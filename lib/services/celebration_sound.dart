import 'package:flutter/services.dart';

/// Plays a distinct celebratory sound effect for each celebration style.
abstract final class CelebrationSound {
  static const _channel = MethodChannel('com.ayushharshit999.taskblast/sound');

  static Future<void> play(String celebrationId) async {
    try {
      await _channel.invokeMethod<void>('playCelebration', {
        'style': celebrationId,
      });
    } on MissingPluginException {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {
      // Ignore audio errors on unsupported platforms/tests.
    }
  }
}
