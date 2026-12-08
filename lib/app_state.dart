import 'package:material_ui/material_ui.dart';

import 'l10n/strings.dart';
import 'models/watheera_models.dart';
import 'services/alert_service.dart';
import 'services/auth_service.dart';
import 'services/rule_engine.dart';
import 'services/sync_service.dart';
import 'services/trip_manager.dart';

/// One shared instance of each service for the whole app.
class AppState {
  AppState._();
  static final AppState instance = AppState._();

  bool firebaseReady = false;

  final AuthService auth = AuthService();
  final SyncService sync = SyncService();
  final RuleEngine ruleEngine = const RuleEngine();
  final AlertService alerts = AlertService();
  late final TripManager trips = TripManager(syncService: sync);

  final ValueNotifier<Language> language = ValueNotifier(Language.arabic);
  User? currentUser;

  /// Profile setting: start a trip by itself above driving speed (UC-03).
  bool autoStartOn = true;

  // Registration data kept between the register, consent and OTP screens.
  String pendingName = '';
  String pendingMobile = '';
  String pendingPassword = '';

  String t(String key) => S.of(key, language.value);

  bool get isArabic => language.value == Language.arabic;

  void toggleLanguage() {
    setLanguage(
        language.value == Language.arabic ? Language.english : Language.arabic);
  }

  void setLanguage(Language lang) {
    language.value = lang;
    currentUser?.setLanguage(lang);
  }
}

/// Design tokens of the WATHEERA look (deep emerald, ink and gold).
class AppColors {
  // Brand
  static const primary = Color(0xFF0E4F48); // deep emerald
  static const mid = Color(0xFF1F6E5E);
  static const dark = Color(0xFF08332E);
  static const light = Color(0xFFE6F0ED);
  static const gold = Color(0xFFC9A24A);
  static const goldSoft = Color(0xFFF1D58E);

  // Neutrals
  static const ink = Color(0xFF0B1412); // headers, stats strips
  static const inkSoft = Color(0xFF0F1C19);
  static const road = Color(0xFF17221F);
  static const ground = Color(0xFFF2F4F3); // screen background
  static const field = Color(0xFFF3F6F5);
  static const line = Color(0xFFE3EAE8);
  static const text = Color(0xFF0B1412);
  static const muted = Color(0xFF5B6B66);
  static const mint = Color(0xFFA9C4BC); // text on dark

  // Status
  static const alert = Color(0xFFB3261E);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFF8A8E);
  static const warning = Color(0xFFF0B43C);
  static const success = Color(0xFF1FA35B);
  static const successBright = Color(0xFF3DDC84);
  static const blue = Color(0xFF2D6CDF);

  /// Green for safe, amber for attention, red for risky.
  static Color forScore(int score) {
    if (score >= 80) return success;
    if (score >= 50) return warning;
    return danger;
  }
}
