// File: lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAB36737T3g64rexwjb5fmsa8CBnJ6R9Js",
    appId: "1:107892416017:web:39f473b24b97abb05e1bb0",
    messagingSenderId: "107892416017",
    projectId: "flashquizapp-58947",
    storageBucket: "flashquizapp-58947.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAB36737T3g64rexwjb5fmsa8CBnJ6R9Js",
    appId: "1:107892416017:android:39f473b24b97abb05e1bb0",
    messagingSenderId: "107892416017",
    projectId: "flashquizapp-58947",
    storageBucket: "flashquizapp-58947.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "YOUR_IOS_API_KEY",
    appId: "YOUR_IOS_APP_ID",
    messagingSenderId: "107892416017",
    projectId: "flashquizapp-58947",
    storageBucket: "flashquizapp-58947.firebasestorage.app",
    iosBundleId: "com.example.flash",
  );

  static const FirebaseOptions macos = ios;
  static const FirebaseOptions windows = android;
  static const FirebaseOptions linux = android;
}
