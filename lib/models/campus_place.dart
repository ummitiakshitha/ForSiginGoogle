// ──────────────────────────────────────────────
//  CAMPUS PLACE MODEL
// ──────────────────────────────────────────────

class CampusPlace {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String type; // e.g. 'library', 'cafeteria'

  const CampusPlace({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.type,
  });

  factory CampusPlace.fromMap(Map<String, dynamic> map, String docId) {
    return CampusPlace(
      id: docId,
      name: map['name'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      type: map['type'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
  }
}
