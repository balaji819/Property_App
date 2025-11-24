// lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      // case TargetPlatform.macOS:
      //   return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // 🌐 WEB CONFIG (from your firebaseConfig)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyD-vOgXYrEl0HnWBcmd7AqM6krTQHr1VIo",
    authDomain: "sample-project-42422.firebaseapp.com",
    projectId: "sample-project-42422",
    storageBucket: "sample-project-42422.firebasestorage.app",
    messagingSenderId: "669980023976",
    appId: "1:669980023976:web:4443c59aa485dd5755369d",
    measurementId: "G-L14SWSBHTW",
  );

  // 🤖 ANDROID CONFIG (from google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAFkK76Gky7z0zYaChDJRGBODWZBo4hoTg",
    appId: "1:669980023976:android:632aa76f9458c5e355369d",
    messagingSenderId: "669980023976",
    projectId: "sample-project-42422",
    storageBucket: "sample-project-42422.firebasestorage.app",
  );

  // 🍎 iOS CONFIG (PLACEHOLDERS — replace when you add iOS app)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "YOUR_IOS_API_KEY",
    appId: "YOUR_IOS_APP_ID",
    messagingSenderId: "669980023976",
    projectId: "sample-project-42422",
    storageBucket: "sample-project-42422.firebasestorage.app",
    iosBundleId: "YOUR_IOS_BUNDLE_ID",
  );

  // 🍏 macOS CONFIG (PLACEHOLDERS)
  // static const FirebaseOptions macos = FirebaseOptions(
  //   apiKey: "YOUR_MACOS_API_KEY",
  //   appId: "YOUR_MACOS_APP_ID",
  //   messagingSenderId: "669980023976",
  //   projectId: "sample-project-42422",
  //   storageBucket: "sample-project-42422.firebasestorage.app",
  //   iosBundleId: "YOUR_MACOS_BUNDLE_ID",
  // );
}
