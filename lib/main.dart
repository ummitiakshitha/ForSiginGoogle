import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart' as app;
import 'providers/location_provider.dart';
import 'providers/campus_places_provider.dart';
import 'providers/help_request_provider.dart';
import 'providers/chat_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';

/// ──────────────────────────────────────────────
///  CAMPUS HELPER — Entry Point
/// ──────────────────────────────────────────────

/// Global flag — true when Firebase is configured and ready.
bool isFirebaseReady = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to init Firebase — app still works (demo mode) if it fails.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseReady = true;
  } catch (e) {
    debugPrint('⚠️ Firebase init failed: $e');
    debugPrint('   App will run in demo mode (no backend).');
  }

  runApp(const CampusHelperApp());
}

class CampusHelperApp extends StatelessWidget {
  const CampusHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => app.AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => CampusPlacesProvider()),
        ChangeNotifierProvider(create: (_) => HelpRequestProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: 'Campus Helper',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/login': (_) => const LoginScreen(),
          '/onboarding': (_) => const OnboardingScreen(),
          '/home': (_) => const HomeScreen(),
        },
      ),
    );
  }
}
