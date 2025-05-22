import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unigreen/providers/themeprovider.dart';
import 'package:unigreen/services/geolocator.dart';
import 'package:unigreen/services/notifications.dart';
import 'package:unigreen/utils.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background/flutter_background.dart';
import 'auth/login.dart';
import 'home.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize shared prefs
  await SharedPreferences.getInstance();

  // Initialize notifications
  await initializeNotifications();

  // Start background task
  await startBackgroundTask();

  // Launch the app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> startBackgroundTask() async {
  bool success = await FlutterBackground.initialize();
  if (success) {
    FlutterBackground.enableBackgroundExecution();
    checkSpeed(); // Your background logic
  }
}

final navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: Utils.messengerKey,
      theme: Provider.of<ThemeProvider>(context).themeData,
      home: AnimatedSplashScreen(
        splash: 'assets/unigreensplashscreen.gif',
        splashIconSize: 2000.0,
        nextScreen: const AuthStreamBuilder(),
        backgroundColor: Colors.black,
        duration: 3000,
        splashTransition: SplashTransition.fadeTransition,
        centered: true,
      ),
    );
  }
}

class AuthStreamBuilder extends StatelessWidget {
  const AuthStreamBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (snapshot.hasData) {
          return const Home();
        } else if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text('Error')));
        } else {
          return const LoginPage();
        }
      },
    );
  }
}