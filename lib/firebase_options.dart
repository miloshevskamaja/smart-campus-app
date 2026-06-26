// ВАЖНО: Овој фајл е placeholder.
// Откако ќе го поврзеш Firebase проектот, замени ја содржината со
// генерираната содржина од: flutterfire configure
//
// Чекори:
//   1. dart pub global activate flutterfire_cli
//   2. flutterfire configure --project=ТВОЈОТ_FIREBASE_PROJECT_ID
//
// Или рачно: копирај го google-services.json во android/app/
// и GoogleService-Info.plist во ios/Runner/

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions не е конфигуриран за оваа платформа.',
        );
    }
  }

  // ЗАМЕНИ ГИ ОВИЕ ВРЕДНОСТИ со вредностите од твојот Firebase проект!

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCGrwSZlCcMA1PwYxiYcCqOKSxSzIwyREo',
    appId: '1:871060672032:android:1bd8fa60bf984f796cb645',
    messagingSenderId: '871060672032',
    projectId: 'smart-campus-app-95930',
    storageBucket: 'smart-campus-app-95930.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.finki.smartcampus',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  );
}
