import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    return web;
  }

  static bool get isConfigured {
    return !web.apiKey.startsWith('YOUR_') &&
        !web.appId.startsWith('YOUR_') &&
        !web.projectId.startsWith('YOUR_');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7rHaObQeLIlsIx3_ZCBheW6dbWo0BKeQ',
    appId: '1:366686078010:web:91f65cf0dffb6b64f62103',
    messagingSenderId: '366686078010',
    projectId: 'student-app-12b95',
    authDomain: 'student-app-12b95.firebaseapp.com',
    storageBucket: 'student-app-12b95.firebasestorage.app',
  );
}
