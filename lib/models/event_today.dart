// ──────────────────────────────────────────────
//  EVENT TODAY MODEL
// ──────────────────────────────────────────────

class EventToday {
  final String id;
  final String eventName;
  final String locationName;
  final String time;

  const EventToday({
    required this.id,
    required this.eventName,
    required this.locationName,
    required this.time,
  });

  factory EventToday.fromMap(Map<String, dynamic> map, String docId) {
    return EventToday(
      id: docId,
      eventName: map['eventName'] ?? '',
      locationName: map['locationName'] ?? '',
      time: map['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventName': eventName,
      'locationName': locationName,
      'time': time,
    };
  }
}
