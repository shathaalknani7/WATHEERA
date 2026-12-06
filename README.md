# WATHEERA – Sprint 1

Driving behavior monitoring app (University of Jeddah, Project 1).
Sprint 1 covers PB-01 to PB-04: account with OTP, trip recording, rule-based
risky-driving detection, and offline alerts in Arabic and English.

## Project structure

```
lib/
  main.dart                  App start, theme, Arabic/English direction
  app_state.dart             Shared services, current user, language
  models/watheera_models.dart  Domain classes and enums (Table 5.1)
  services/
    auth_service.dart        AuthService      – register, OTP, login (PB-01)
    trip_manager.dart        TripManager      – start/end trips, auto start (PB-02)
    sensor_collector.dart    SensorCollector  – GPS, accelerometer, gyroscope, reorientAxes (PB-02)
    sync_service.dart        SyncService      – local storage (sqflite) + upload when online
    rule_engine.dart         RuleEngine       – speeding, harsh braking, aggressive acceleration (PB-03)
    alert_service.dart       AlertService     – offline sound + on-screen alert (PB-04)
  l10n/strings.dart          Arabic and English text
  screens/                   Login, register, consent, OTP, permissions, home,
                             active trip (with alert overlay), trip summary
test/
  sprint1_unit_test.dart     UT-01 … UT-08 (Table 6.2)
  widget_test.dart           Smoke test: app opens, language switch
assets/sounds/safety_alert.wav
```

## 1. Run the unit tests (no Firebase needed)

```
flutter pub get
flutter test
```

Copy the result of each test (pass / fail) into Table 6.2 of the report.

## 2. Connect Firebase (once, by one team member)

The app opens without Firebase, but sign-up and login need it.

1. Create a project at https://console.firebase.google.com
2. Authentication → Sign-in method → enable **Phone** and **Email/Password**.
3. Authentication → Sign-in method → Phone → **Phone numbers for testing**:
   add a number such as `+966 50 000 0001` with code `123456`.
   This lets you test OTP without a real SMS.
4. Firestore Database → Create database (test mode is fine for Sprint 1).
5. In this folder run:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Choose the project and Android (and iOS if needed). This adds
   `google-services.json` and the Gradle settings automatically.
6. Android phone sign-in also needs the SHA keys:
   `cd android && ./gradlew signingReport`, then add SHA-1 and SHA-256 under
   Project settings → Your apps → Android.

## 3. Run on a phone

```
flutter run
```

Use a real phone (not an emulator) so GPS and motion sensors work.

### iOS only
In `ios/Podfile`, inside `post_install`, enable the permissions used by
`permission_handler`:
```
target.build_configurations.each do |config|
  config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= ['$(inherited)',
    'PERMISSION_LOCATION=1', 'PERMISSION_SENSORS=1']
end
```

## Testing risky events for screenshots and acceptance tests

- **Speeding** triggers above 130 km/h (120 km/h limit + 10 km/h margin).
- **Harsh braking** triggers at 0.45 G or more while the speed drops.
- **Aggressive acceleration** triggers at 0.40 G or more while the speed rises.
- Do **not** create real dangerous driving. Use controlled tests as allowed by
  DC-06 (Section 3.6): for example a passenger holds the phone in a slow,
  safe car park run, or the thresholds are temporarily lowered in
  `RuleEngine` for a demo build. Write in the report which method you used.
