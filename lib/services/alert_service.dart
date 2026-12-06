import 'package:audioplayers/audioplayers.dart';

import '../models/watheera_models.dart';

/// Gives the offline sound and on-screen alert and skips repeated alerts
/// (FR-04, NFR-01, NFR-07, PB-04). Everything here works without internet:
/// the sound is bundled with the app and the messages are in the code.
class AlertService {
  // Created on the first alert, not at app start, so screens and widget
  // tests that never play a sound do not touch the audio plugin.
  late final AudioPlayer _player = AudioPlayer();
  DrivingEvent? _lastAlertedEvent;

  Future<Alert?> issueAlert(DrivingEvent e, User user) async {
    if (_lastAlertedEvent != null && e.isRepeatOf(_lastAlertedEvent!)) {
      return null;
    }
    _lastAlertedEvent = e;

    final String message = localizedMessage(e.type, user.language);
    final AlertMode mode = user.soundAlertsOn
        ? AlertMode.soundAndScreen
        : AlertMode.vibrateAndScreen;

    if (user.soundAlertsOn) {
      await _player.play(AssetSource('sounds/safety_alert.wav'));
    }

    return Alert(
      alertId: 'alrt_${DateTime.now().millisecondsSinceEpoch}',
      issuedAt: DateTime.now(),
      message: message,
      mode: mode,
    );
  }

  /// Arabic and English alert text (NFR-07).
  static String localizedMessage(EventType type, Language language) {
    const messages = {
      EventType.speeding: {
        Language.arabic: 'انتبه! سرعتك أعلى من الحد المسموح',
        Language.english: 'Slow down! You are over the speed limit',
      },
      EventType.harshBraking: {
        Language.arabic: 'انتبه! فرملة مفاجئة',
        Language.english: 'Careful! Harsh braking detected',
      },
      EventType.aggressiveAcceleration: {
        Language.arabic: 'انتبه! تسارع حاد',
        Language.english: 'Careful! Aggressive acceleration detected',
      },
    };
    return messages[type]![language]!;
  }

  void reset() => _lastAlertedEvent = null;

  Future<void> dispose() => _player.dispose();
}
