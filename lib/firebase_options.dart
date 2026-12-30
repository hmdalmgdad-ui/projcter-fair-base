import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return android;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBWbB3RT2MVBjwsxaQzC_1AB8XHUa8DFV8',
    appId: '1:13285644336:web:6d63c27f117330625775f5',
    messagingSenderId: '13285644336',
    projectId: 'shatha-6a893',
    authDomain: 'shatha-6a893.firebaseapp.com',
    storageBucket: 'shatha-6a893.firebasestorage.app',
    measurementId: 'G-26BM4MF6M9',
  );
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB25COwa7Fy6ksieZwzakMmxerIldA4V20',
    appId: '1:13285644336:android:c2b383f2dba413985775f5',
    messagingSenderId: '13285644336',
    projectId: 'shatha-6a893',
    storageBucket: 'shatha-6a893.firebasestorage.app',
  );
}
