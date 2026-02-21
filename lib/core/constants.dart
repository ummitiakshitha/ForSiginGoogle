import 'package:flutter/material.dart';

/// ──────────────────────────────────────────────
///  APP-WIDE CONSTANTS
/// ──────────────────────────────────────────────

class AppConstants {
  AppConstants._();

  // ── Colours ──────────────────────────────────
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color secondaryGreen = Color(0xFF2E7D32);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color surfaceWhite = Colors.white;
  static const Color accentGradientStart = Color(0xFF66BB6A);
  static const Color accentGradientEnd = Color(0xFF2E7D32);

  // ── Firestore Collections ────────────────────
  static const String usersCollection = 'users';
  static const String campusPlacesCollection = 'campus_places';
  static const String eventsTodayCollection = 'events_today';
  static const String requestsCollection = 'requests';

  // ── API Keys (replace with your own) ─────────
  static const String openRouterApiKey = 'YOUR_OPENROUTER_API_KEY';
  static const String openRouterModel = 'google/gemini-2.0-flash-001';
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  // ── Misc ─────────────────────────────────────
  static const double helpRequestRadiusMeters = 250;
  static const Duration splashDuration = Duration(seconds: 2);
}
