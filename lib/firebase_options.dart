import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBTjQHPBYj0QaYrpNIX2Ko0JFQagxY5npk', 
    appId: '1:1022632239128:android:970fc908c4501bc63ee36d',
    messagingSenderId: '1022632239128',
    projectId: 'lasplendidedatabase',
    storageBucket: 'lasplendidedatabase.firebasestorage.app',
  );

  // Note: If you add Web support later, you would create a Web App in Firebase console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBTjQHPBYj0QaYrpNIX2Ko0JFQagxY5npk',
    appId: '1:1022632239128:android:970fc908c4501bc63ee36d', // Placeholder until Web App is created
    messagingSenderId: '1022632239128',
    projectId: 'lasplendidedatabase',
    authDomain: 'lasplendidedatabase.firebaseapp.com',
    storageBucket: 'lasplendidedatabase.firebasestorage.app',
  );
}