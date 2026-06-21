import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBrpIfmyE13ZJz-k2aSSovm53uo0yBd3hE',
    appId: '1:421816498733:web:b34ca8a5bae68f640516a4',
    messagingSenderId: '421816498733',
    projectId: 'zp-school-app-4acbf',
    authDomain: 'zp-school-app-4acbf.firebaseapp.com',
    storageBucket: 'zp-school-app-4acbf.firebasestorage.app',
    measurementId: 'G-TNZSZHHL2B',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBrpIfmyE13ZJz-k2aSSovm53uo0yBd3hE',
    appId: '1:421816498733:android:18795ae5c3974db80516a4',
    messagingSenderId: '421816498733',
    projectId: 'zp-school-app-4acbf',
    storageBucket: 'zp-school-app-4acbf.firebasestorage.app',
  );
}
