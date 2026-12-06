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

  // Registration data kept between the register, consent and OTP screens.
  String pendingName = '';
  String pendingMobile = '';
  String pendingPassword = '';

  String t(String key) => S.of(key, language.value);

  void toggleLanguage() {
    language.value =
        language.value == Language.arabic ? Language.english : Language.arabic;
    currentUser?.setLanguage(language.value);
  }
}

/// Colors taken from the report (Chapter 4 and 5 tables).
class AppColors {
  static const primary = Color(0xFF1F6E5E);
  static const dark = Color(0xFF0E4F48);
  static const light = Color(0xFFE8F2EF);
  static const alert = Color(0xFFC62828);
  static const warning = Color(0xFFF2A93B);
}
