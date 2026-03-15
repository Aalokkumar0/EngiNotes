import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBWFGtNXjB0_nMwTnE6RtdkoFB5pEIOJsQ',
    appId: '1:527768532790:web:REPLACE_WITH_YOUR_WEB_APP_ID',
    messagingSenderId: '527768532790',
    projectId: 'enginotesapp',
    authDomain: 'enginotesapp.firebaseapp.com',
    storageBucket: 'enginotesapp.firebasestorage.app',
    measurementId: 'G-EPE6XHL9W7',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBWFGtNXjB0_nMwTnE6RtdkoFB5pEIOJsQ',
    appId: '1:527768532790:android:b75a19d105b6998edee597',
    messagingSenderId: '527768532790',
    projectId: 'enginotesapp',
    storageBucket: 'enginotesapp.firebasestorage.app',
  );
}
