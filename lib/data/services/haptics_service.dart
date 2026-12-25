import 'package:vibration/vibration.dart';

class HapticsService {
  Future<bool>? _hasVibrator;

  Future<void> tick() async {
    if (await (_hasVibrator ??= Vibration.hasVibrator())) {
      await Vibration.vibrate(duration: 30);
    }
  }
}
