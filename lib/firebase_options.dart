// Firebase settings for the WATHEERA project (watheera-83aa5).
// Same values as android/app/google-services.json and
// ios/Runner/GoogleService-Info.plist, in the format `flutterfire configure`
// generates, so the app starts on Android and iOS without extra Xcode steps.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('WATHEERA is a mobile app: run it on Android or iOS.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
            'WATHEERA has Firebase settings for Android and iOS only.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBa1eybCTh_JS6uTHznjmIDWuPJB0_wP0Y',
    appId: '1:607882214808:android:6e3adc7034193374fcbfed',
    messagingSenderId: '607882214808',
    projectId: 'watheera-83aa5',
    storageBucket: 'watheera-83aa5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAxY1LHDjaW8h2xdF53Gv8H4ckeq_mmoMY',
    appId: '1:607882214808:ios:a3a261e531ddd6d6fcbfed',
    messagingSenderId: '607882214808',
    projectId: 'watheera-83aa5',
    storageBucket: 'watheera-83aa5.firebasestorage.app',
    iosBundleId: 'com.example.watheera',
  );
}
