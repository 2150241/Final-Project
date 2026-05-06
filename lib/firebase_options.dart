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
    apiKey: 'AIzaSyC1egscDYnW-wKf7wonG-NLTO-cCZXf4Lo',
    appId: '1:1023071235338:web:1ccf7eb59ae19c3ca59ef3',
    messagingSenderId: '1023071235338',
    projectId: 'up2150241',
    authDomain: 'up2150241.firebaseapp.com',
    storageBucket: 'up2150241.firebasestorage.app',
    measurementId: 'G-KS7ZFLJDBZ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDGQ0JDl2-XsPZ9icRVjCIT7GBqhJF1V2U',
    appId: '1:1023071235338:android:e9cd2c3026d78b51a59ef3',
    messagingSenderId: '1023071235338',
    projectId: 'up2150241',
    storageBucket: 'up2150241.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB6b9dfYEeTNYZxZhg67rtMNCdofYt21Z8',
    appId: '1:1023071235338:ios:1c8e2ec9790532f7a59ef3',
    messagingSenderId: '1023071235338',
    projectId: 'up2150241',
    storageBucket: 'up2150241.firebasestorage.app',
    iosBundleId: 'com.example.up2150241',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB6b9dfYEeTNYZxZhg67rtMNCdofYt21Z8',
    appId: '1:1023071235338:ios:1c8e2ec9790532f7a59ef3',
    messagingSenderId: '1023071235338',
    projectId: 'up2150241',
    storageBucket: 'up2150241.firebasestorage.app',
    iosBundleId: 'com.example.up2150241',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC1egscDYnW-wKf7wonG-NLTO-cCZXf4Lo',
    appId: '1:1023071235338:web:8b6e6ef77d398d0ba59ef3',
    messagingSenderId: '1023071235338',
    projectId: 'up2150241',
    authDomain: 'up2150241.firebaseapp.com',
    storageBucket: 'up2150241.firebasestorage.app',
    measurementId: 'G-SPERYVRDSH',
  );
}
