// صدا و لرزش بازی
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';

class FeedbackService {
  FeedbackService() {
    _tickPlayer.setPlayerMode(PlayerMode.lowLatency);
    _fxPlayer.setPlayerMode(PlayerMode.lowLatency);
  }

  final AudioPlayer _tickPlayer = AudioPlayer();
  final AudioPlayer _fxPlayer = AudioPlayer();

  bool soundEnabled = true;
  bool hapticEnabled = true;

  /// تیک چرخش (هر بار که اشاره‌گر از یک قسمت رد می‌شود)
  Future<void> tick() async {
    if (hapticEnabled) {
      await HapticFeedback.selectionClick();
    }
    await _play(_tickPlayer, 'sounds/tick.wav');
  }

  /// شروع چرخش
  Future<void> spinStart() async {
    if (hapticEnabled) {
      await HapticFeedback.lightImpact();
    }
    await _play(_fxPlayer, 'sounds/start.wav');
  }

  /// توقف چرخ
  Future<void> stop() async {
    if (hapticEnabled) {
      await HapticFeedback.heavyImpact();
    }
    await _play(_fxPlayer, 'sounds/stop.wav');
  }

  /// اعلام نتیجه
  Future<void> win() async {
    if (hapticEnabled) {
      await HapticFeedback.mediumImpact();
    }
    await _play(_fxPlayer, 'sounds/win.wav');
  }

  /// نجات یافتن در حالت حذفی
  Future<void> safe() async {
    if (hapticEnabled) {
      await HapticFeedback.selectionClick();
    }
    await _play(_fxPlayer, 'sounds/safe.wav');
  }

  Future<void> _play(AudioPlayer player, String asset) async {
    if (!soundEnabled) return;
    try {
      await player.stop();
      await player.play(AssetSource(asset));
    } catch (_) {
      // اگر صدا پخش نشد، بازی نباید متوقف شود
    }
  }

  void dispose() {
    _tickPlayer.dispose();
    _fxPlayer.dispose();
  }
}

final Provider<FeedbackService> feedbackProvider = Provider<FeedbackService>(
  (ref) {
    final FeedbackService service = FeedbackService();
    ref.listen<AppSettings>(
      settingsProvider,
      (AppSettings? previous, AppSettings next) {
        service.soundEnabled = next.soundEnabled;
        service.hapticEnabled = next.hapticEnabled;
      },
      fireImmediately: true,
    );
    ref.onDispose(service.dispose);
    return service;
  },
);
