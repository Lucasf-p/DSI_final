import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return web;
      default:
        throw UnsupportedError(
          'Firebase configurado apenas para web e Windows. Rode com: flutter run -d chrome',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAuQX32AGH0CaM7Tuw2rqqSKLLeTSRZ1l4',
    appId: '1:499169657350:web:10b556d46a63ed0b86f987',
    messagingSenderId: '499169657350',
    projectId: 'dsi-final-7ac39',
    authDomain: 'dsi-final-7ac39.firebaseapp.com',
    databaseURL: 'https://dsi-final-7ac39-default-rtdb.firebaseio.com',
    storageBucket: 'dsi-final-7ac39.firebasestorage.app',
  );
}
