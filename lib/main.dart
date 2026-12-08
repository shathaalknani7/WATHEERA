import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'firebase_options.dart';
import 'models/watheera_models.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Project watheera-83aa5: settings for Android and iOS (firebase_options.dart).
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppState.instance.firebaseReady = true;
  } catch (_) {
    // The app still opens; sign-up shows a message until Firebase is set up.
    AppState.instance.firebaseReady = false;
  }
  runApp(const WatheeraApp());
}

class WatheeraApp extends StatelessWidget {
  /// The animated splash runs on app start; tests open the login directly.
  final bool showSplash;
  const WatheeraApp({super.key, this.showSplash = true});

  static const font = 'IBMPlexArabic';

  ThemeData _theme() {
    final base = ThemeData(
      fontFamily: font,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.gold,
        error: AppColors.alert,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.ground,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ground,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontFamily: font,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        labelStyle: const TextStyle(color: AppColors.muted),
        floatingLabelStyle: const TextStyle(color: AppColors.primary),
        prefixIconColor: AppColors.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB7C6C1),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(58),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(
              fontFamily: font, fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
              fontFamily: font, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: AppState.instance.language,
      builder: (context, lang, _) => MaterialApp(
        title: 'WATHEERA',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        // Arabic screens read right to left (NFR-07).
        builder: (context, child) => Directionality(
          textDirection:
              lang == Language.arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: showSplash ? const SplashScreen() : const LoginScreen(),
      ),
    );
  }
}
