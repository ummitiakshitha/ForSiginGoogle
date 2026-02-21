import 'package:cloud_firestore/cloud_firestore.dart';

/// ──────────────────────────────────────────────
///  HELP REQUEST MODEL
/// ──────────────────────────────────────────────

class HelpRequest {
  final String requestId;
  final String studentId;
  final String? volunteerId;
  final double lat;
  final double lng;
  final String note;
  final String title;
  final String status; // 'open', 'accepted', 'closed'
  final int? rating;
  final String? feedback;
  final DateTime timestamp;

  const HelpRequest({
    required this.requestId,
    required this.studentId,
    this.volunteerId,
    required this.lat,
    required this.lng,
    required this.note,
    required this.title,
    this.status = 'open',
    this.rating,
    this.feedback,
    required this.timestamp,
  });

  factory HelpRequest.fromMap(Map<String, dynamic> map, String docId) {
    return HelpRequest(
      requestId: docId,
      studentId: map['studentId'] ?? '',
      volunteerId: map['volunteerId'],
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      note: map['note'] ?? '',
      title: map['title'] ?? '',
      status: map['status'] ?? 'open',
      rating: map['rating'],
      feedback: map['feedback'],
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'volunteerId': volunteerId,
      'lat': lat,
      'lng': lng,
      'note': note,
      'title': title,
      'status': status,
      'rating': rating,
      'feedback': feedback,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  bool get isOpen => status == 'open';
  bool get isAccepted => status == 'accepted';
  bool get isClosed => status == 'closed';
}
