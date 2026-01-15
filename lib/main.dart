/// Snake Duel - Main Entry Point
/// 
/// This file initializes the Flutter application, sets up Firebase,
/// and configures the app-wide providers and theme.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Set up Firebase initialization
///   - Configured app-wide providers
///   - Applied custom theme with Orbitron font

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'config/theme.dart';
import 'providers/game_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/room_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock to portrait mode for consistent gameplay
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Hide status bar during gameplay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  // Initialize Firebase (uncomment when firebase_options.dart is generated)
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  
  runApp(const SnakeDuelApp());
}

/// The root widget of the Snake Duel application.
/// 
/// Sets up providers for state management and applies the custom theme.
class SnakeDuelApp extends StatelessWidget {
  const SnakeDuelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => RoomProvider()),
      ],
      child: MaterialApp(
        title: 'Snake Duel',
        debugShowCheckedModeBanner: false,
        theme: SnakeDuelTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

