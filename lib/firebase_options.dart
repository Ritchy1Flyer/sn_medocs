// Configuration Firebase — projet pharmacierecherche (liaison manuelle console).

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
      default:
        throw UnsupportedError(
          'Plateforme non supportée pour ce projet.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDnS-uV1VIPzGGVofE55-gjOUKJCFN1Vh8',
    appId: '1:1082464607424:android:ff140733ddcd24b3b0a125',
    messagingSenderId: '1082464607424',
    projectId: 'pharmacierecherche',
    authDomain: 'pharmacierecherche.firebaseapp.com',
    storageBucket: 'pharmacierecherche.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDnS-uV1VIPzGGVofE55-gjOUKJCFN1Vh8',
    appId: '1:1082464607424:android:ff140733ddcd24b3b0a125',
    messagingSenderId: '1082464607424',
    projectId: 'pharmacierecherche',
    storageBucket: 'pharmacierecherche.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDnS-uV1VIPzGGVofE55-gjOUKJCFN1Vh8',
    appId: '1:1082464607424:android:ff140733ddcd24b3b0a125',
    messagingSenderId: '1082464607424',
    projectId: 'pharmacierecherche',
    storageBucket: 'pharmacierecherche.firebasestorage.app',
    iosBundleId: 'com.example.pharma_loc',
  );
}
