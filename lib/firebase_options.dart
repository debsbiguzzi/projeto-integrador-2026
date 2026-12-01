import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// config do projeto garimpinhos-afc4a (console > configuracoes do projeto > seus apps)
// por enquanto so web; para android/ios rodar `flutterfire configure`
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError('Firebase configurado so para web. Rode `flutterfire configure` para as outras plataformas.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCBlmBep9Pk7hTPYxW6FkRLO4PNXBCUqt4',
    appId: '1:456572841280:web:649d9b1b0cc3dc436e5ea5',
    messagingSenderId: '456572841280',
    projectId: 'garimpinhos-afc4a',
    authDomain: 'garimpinhos-afc4a.firebaseapp.com',
    storageBucket: 'garimpinhos-afc4a.firebasestorage.app',
  );
}
