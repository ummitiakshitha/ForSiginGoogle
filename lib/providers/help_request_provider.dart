import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/help_request.dart';
import '../services/firestore_service.dart';
import 'package:uuid/uuid.dart';

/// ──────────────────────────────────────────────
///  HELP REQUEST PROVIDER
/// ──────────────────────────────────────────────

class HelpRequestProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  List<HelpRequest> _openRequests = [];
  List<HelpRequest> _myRequests = [];
  bool _isLoading = false;
  StreamSubscription? _openSub;
  StreamSubscription? _mySub;

  List<HelpRequest> get openRequests => _openRequests;
  List<HelpRequest> get myRequests => _myRequests;
  bool get isLoading => _isLoading;

  /// Listen to all open requests (for volunteers).
  void listenOpenRequests() {
    _openSub = _firestoreService.openRequestsStream().listen((list) {
      _openRequests = list;
      notifyListeners();
    });
  }

  /// Listen to requests created by this student.
  void listenMyRequests(String userId) {
    _mySub = _firestoreService.userRequestsStream(userId).listen((list) {
      _myRequests = list;
      notifyListeners();
    });
  }

  /// Raise a new help request (student).
  Future<bool> raiseRequest({
    required String studentId,
    required String title,
    required String note,
    required double lat,
    required double lng,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final req = HelpRequest(
        requestId: _uuid.v4(),
        studentId: studentId,
        title: title,
        note: note,
        lat: lat,
        lng: lng,
        timestamp: DateTime.now(),
      );
      await _firestoreService.createRequest(req);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Accept a request (volunteer).
  Future<bool> acceptRequest(String requestId, String volunteerId) async {
    _isLoading = true;
    notifyListeners();
    final ok = await _firestoreService.acceptRequest(requestId, volunteerId);
    _isLoading = false;
    notifyListeners();
    return ok;
  }

  /// Close / resolve a request.
  Future<void> closeRequest(
    String requestId, {
    required int rating,
    required String feedback,
  }) async {
    await _firestoreService.closeRequest(
      requestId,
      rating: rating,
      feedback: feedback,
    );
  }

  /// Filter open requests within a radius from a point.
  List<HelpRequest> nearbyOpenRequests(
    double lat,
    double lng,
    double radiusMeters,
  ) {
    return _openRequests.where((r) {
      final d = _haversine(lat, lng, r.lat, r.lng);
      return d <= radiusMeters;
    }).toList();
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000.0;
    final dLat = (lat2 - lat1) * (pi / 180);
    final dLon = (lon2 - lon1) * (pi / 180);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180)) *
            cos(lat2 * (pi / 180)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  @override
  void dispose() {
    _openSub?.cancel();
    _mySub?.cancel();
    super.dispose();
  }
}
