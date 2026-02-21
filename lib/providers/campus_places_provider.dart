import 'dart:async';
import 'package:flutter/material.dart';
import '../models/campus_place.dart';
import '../services/firestore_service.dart';

/// ──────────────────────────────────────────────
///  CAMPUS PLACES PROVIDER
/// ──────────────────────────────────────────────

class CampusPlacesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<CampusPlace> _places = [];
  StreamSubscription? _sub;

  List<CampusPlace> get places => _places;

  void init() {
    _sub = _firestoreService.campusPlacesStream().listen((list) {
      _places = list;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
