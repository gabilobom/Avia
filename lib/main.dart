import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/avia_app.dart';
import 'telas/comum/valores.dart';

const _opcoesDaWeb = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
  appId: String.fromEnvironment('FIREBASE_APP_ID'),
  messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
  projectId: 'avia-2890b',
  authDomain: 'avia-2890b.firebaseapp.com',
  storageBucket: 'avia-2890b.firebasestorage.app',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: kIsWeb ? _opcoesDaWeb : null);
  await carregarVisibilidadeDosValores();
  runApp(const ProviderScope(child: AviaApp()));
}
