import 'dart:developer' as dev;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

import 'app_navigator.dart';
import 'screens/login_screen.dart';
import 'screens/panic_home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/background_service.dart' as bg;
import 'services/config_service.dart';
import 'services/connectivity_service.dart';
import 'services/fcm_service.dart';
import 'services/home_controller.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  dev.log('Handling background message: ${message.messageId}');
  if (message.notification != null) {
    debugPrint('Background notification: ${message.notification?.title}');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (error, stackTrace) {
    dev.log('Firebase initialization error', error: error, stackTrace: stackTrace);
  }

  final storage = StorageService();
  await storage.init();
  ConfigService().init();
  await NotificationService().init(requestPermission: !storage.isFirstRun);
  if (Firebase.apps.isNotEmpty) {
    ConnectivityService().connect();
  } else {
    dev.log('Firebase aún no está configurado; la app queda en modo local.');
  }
  await bg.BackgroundService().initialize();
  HomeController().init();

  const physicalButtonChannel =
      MethodChannel('com.example.panic_button_flutter/physical_buttons');
  physicalButtonChannel.setMethodCallHandler((call) async {
    if (call.method == 'onPhysicalButtonTrigger') {
      final trigger = call.arguments?['trigger'] ?? 'physical_button';
      FlutterBackgroundService().invoke(
        'internal_physical_trigger',
        {'trigger': trigger},
      );
    }
  });

  if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
    FCMService().initialize();
    await FlutterBackgroundService().startService();
    await AuthService().syncProfile();
  }

  runApp(PanicButtonApp(storage: storage));
}

class PanicButtonApp extends StatelessWidget {
  final StorageService storage;
  const PanicButtonApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      title: 'S.O.S.PY · Emergencias Ciudadanas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const PanicHomeScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
