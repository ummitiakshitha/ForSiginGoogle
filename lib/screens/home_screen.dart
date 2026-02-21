import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart' show isFirebaseReady;
import '../providers/auth_provider.dart' as app;
import '../providers/location_provider.dart';
import '../providers/campus_places_provider.dart';
import '../providers/help_request_provider.dart';
import 'find_me_screen.dart';
import 'ai_chat_screen.dart';
import 'request_help_screen.dart';

/// ──────────────────────────────────────────────
///  HOME SCREEN — Bottom navigation shell
/// ──────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _screens = const [
    FindMeScreen(),
    AIChatScreen(),
    RequestHelpScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initProviders();
  }

  void _initProviders() {
    // Location always works (GPS, no Firebase needed)
    final locProvider = context.read<LocationProvider>();
    locProvider.init();

    // These depend on Firestore — only init when Firebase is ready
    if (isFirebaseReady) {
      final placesProvider = context.read<CampusPlacesProvider>();
      placesProvider.init();

      final authProvider = context.read<app.AuthProvider>();
      final helpProvider = context.read<HelpRequestProvider>();

      if (authProvider.userModel != null) {
        if (authProvider.userModel!.isVolunteer) {
          helpProvider.listenOpenRequests();
        } else {
          helpProvider.listenMyRequests(authProvider.uid!);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map_rounded),
              activeIcon: Icon(Icons.map_rounded),
              label: 'Find Me',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: Icon(Icons.chat_bubble_rounded),
              label: 'AI Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.handshake_outlined),
              activeIcon: Icon(Icons.handshake_rounded),
              label: 'Help',
            ),
          ],
        ),
      ),
    );
  }
}
