// ⚠️  THIS FILE IS A PLACEHOLDER.
//
// Run the following command from your project root to generate the real version:
//
//   flutterfire configure --project=<your-firebase-project-id>
//
// That command will overwrite this file with your actual Firebase credentials.
// Do NOT commit real credentials to source control.

// ignore_for_file: type=lint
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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ── Replace every 'TODO' value below with your real Firebase config ──────
  // Run `flutterfire configure` to do this automatically.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAABWR4mrBHrJ3d7w3ADULZPG41sd7JRGg',
    appId: '1:684381317354:web:b279508492f2c7d7aa4f93',
    messagingSenderId: '684381317354',
    projectId: 'banzon-gradeapp',
    authDomain: 'banzon-gradeapp.firebaseapp.com',
    storageBucket: 'banzon-gradeapp.firebasestorage.app',
    measurementId: 'G-Y6V8SDFBWT',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAqwIQCdhHyHnWQfLbbfxwCSWSrsu7V4zg',
    appId: '1:684381317354:android:013a860223ca0067aa4f93',
    messagingSenderId: '684381317354',
    projectId: 'banzon-gradeapp',
    storageBucket: 'banzon-gradeapp.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TODO',
    appId: 'TODO',
    messagingSenderId: 'TODO',
    projectId: 'TODO',
    storageBucket: 'TODO',
    iosClientId: 'TODO',
    iosBundleId: 'TODO',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'TODO',
    appId: 'TODO',
    messagingSenderId: 'TODO',
    projectId: 'TODO',
    storageBucket: 'TODO',
    iosClientId: 'TODO',
    iosBundleId: 'TODO',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'TODO',
    appId: 'TODO',
    messagingSenderId: 'TODO',
    projectId: 'TODO',
    authDomain: 'TODO',
    storageBucket: 'TODO',
  );
}