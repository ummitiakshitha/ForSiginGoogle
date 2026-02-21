import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';

/// ──────────────────────────────────────────────
///  LOCATION PROVIDER
/// ──────────────────────────────────────────────

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  bool _hasPermission = false;
  StreamSubscription<Position>? _positionSub;

  Position? get currentPosition => _currentPosition;
  bool get hasPermission => _hasPermission;
  double get lat => _currentPosition?.latitude ?? 0;
  double get lng => _currentPosition?.longitude ?? 0;

  /// Init: request permission + start tracking.
  /// On web / desktop, geolocator can crash — we use a safe fallback.
  Future<void> init() async {
    // On web/desktop, geolocator's native JS interop can crash.
    // Fall back gracefully so the app renders.
    if (kIsWeb) {
      debugPrint('⚠️ Location: running on web — using default fallback.');
      return;
    }

    try {
      _hasPermission = await _locationService.requestPermission();
      if (_hasPermission) {
        _currentPosition = await _locationService.getCurrentPosition();
        notifyListeners();
        _startTracking();
      }
    } catch (e) {
      debugPrint('⚠️ Location init failed: $e');
    }
  }

  void _startTracking() {
    _positionSub = _locationService.positionStream().listen((pos) {
      _currentPosition = pos;
      notifyListeners();
    });
  }

  double distanceTo(double lat, double lng) {
    if (_currentPosition == null) return double.infinity;
    return _locationService.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      lat,
      lng,
    );
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }
}
