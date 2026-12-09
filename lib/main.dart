import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:vistacare/core/theme.dart';
import 'package:vistacare/providers/auth_provider.dart';
import 'package:vistacare/screens/splash_screen.dart';
import 'firebase_options.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background messages
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // Request permission
  await FirebaseMessaging.instance.requestPermission();
  runApp(const VistaCareApp());
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}


class VistaCareApp extends StatelessWidget {
  const VistaCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VistaCareAuthProvider()),
      ],
      child: MaterialApp(
        title: 'VistaCare',
        debugShowCheckedModeBanner: false,
        theme: vistaCareTheme,
        home: const SplashScreen(),
      ),
    );
  }
}