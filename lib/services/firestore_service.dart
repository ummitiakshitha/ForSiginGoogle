import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';
import '../models/user_model.dart';
import '../models/campus_place.dart';
import '../models/event_today.dart';
import '../models/help_request.dart';

/// ──────────────────────────────────────────────
///  FIRESTORE SERVICE — CRUD for all collections
/// ──────────────────────────────────────────────

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Users ────────────────────────────────────

  Future<void> createUser(UserModel user) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc =
        await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateUserLocation(
      String uid, double lat, double lng) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'lat': lat, 'lng': lng});
  }

  // ── Campus Places ───────────────────────────

  Stream<List<CampusPlace>> campusPlacesStream() {
    return _db
        .collection(AppConstants.campusPlacesCollection)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CampusPlace.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<CampusPlace>> getCampusPlaces() async {
    final snap =
        await _db.collection(AppConstants.campusPlacesCollection).get();
    return snap.docs
        .map((doc) => CampusPlace.fromMap(doc.data(), doc.id))
        .toList();
  }

  // ── Events Today ─────────────────────────────

  Stream<List<EventToday>> eventsTodayStream() {
    return _db
        .collection(AppConstants.eventsTodayCollection)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EventToday.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<EventToday>> getEventsToday() async {
    final snap =
        await _db.collection(AppConstants.eventsTodayCollection).get();
    return snap.docs
        .map((doc) => EventToday.fromMap(doc.data(), doc.id))
        .toList();
  }

  // ── Help Requests ────────────────────────────

  Future<void> createRequest(HelpRequest request) async {
    await _db
        .collection(AppConstants.requestsCollection)
        .doc(request.requestId)
        .set(request.toMap());
  }

  Stream<List<HelpRequest>> openRequestsStream() {
    return _db
        .collection(AppConstants.requestsCollection)
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HelpRequest.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<HelpRequest>> userRequestsStream(String userId) {
    return _db
        .collection(AppConstants.requestsCollection)
        .where('studentId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HelpRequest.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Accepts a request using a transaction (only one volunteer can accept)
  Future<bool> acceptRequest(
      String requestId, String volunteerId) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _db
            .collection(AppConstants.requestsCollection)
            .doc(requestId);
        final snap = await tx.get(ref);
        if (snap.data()?['status'] != 'open') {
          throw Exception('Request already taken');
        }
        tx.update(ref, {
          'status': 'accepted',
          'volunteerId': volunteerId,
        });
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> closeRequest(
    String requestId, {
    required int rating,
    required String feedback,
  }) async {
    await _db
        .collection(AppConstants.requestsCollection)
        .doc(requestId)
        .update({
      'status': 'closed',
      'rating': rating,
      'feedback': feedback,
    });
  }
}
