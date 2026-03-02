import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Generated Firebase configuration for Campus Helper.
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
      default:
        return web; // fallback
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC8Xo331X78q4WzJXRKlq2JmwykFBQp1Ws',
    appId: '1:766074759632:web:f842a9b9f4bed778bd71d5',
    messagingSenderId: '766074759632',
    projectId: 'noteapp-83886',
    authDomain: 'noteapp-83886.firebaseapp.com',
    storageBucket: 'noteapp-83886.firebasestorage.app',
    measurementId: 'G-HFDYNVV410',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCzjmz3y2tFBnlWYT0fGeHkpqyt121FYck',
    appId: '1:766074759632:android:7515933fc0fd54a1bd71d5',
    messagingSenderId: '766074759632',
    projectId: 'noteapp-83886',
    storageBucket: 'noteapp-83886.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC8Xo331X78q4WzJXRKlq2JmwykFBQp1Ws',
    appId: '1:766074759632:ios:f842a9b9f4bed778bd71d5',
    messagingSenderId: '766074759632',
    projectId: 'noteapp-83886',
    storageBucket: 'noteapp-83886.firebasestorage.app',
  );
}
