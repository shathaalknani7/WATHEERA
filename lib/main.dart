import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'firebase_options.dart';
import 'models/watheera_models.dart';
import 'screens/login_screen.dart';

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
  const WatheeraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: AppState.instance.language,
      builder: (context, lang, _) => MaterialApp(
        title: 'WATHEERA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          scaffoldBackgroundColor: Colors.white,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.light,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        // Arabic screens read right to left (NFR-07).
        builder: (context, child) => Directionality(
          textDirection:
              lang == Language.arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
