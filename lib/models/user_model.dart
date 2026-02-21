// ──────────────────────────────────────────────
//  USER MODEL
// ──────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String role; // 'student' or 'volunteer'
  final double lat;
  final double lng;
  final bool isAvailable;
  final String? department;
  final String? year;

  const UserModel({
    required this.uid,
    required this.name,
    required this.role,
    this.lat = 0,
    this.lng = 0,
    this.isAvailable = true,
    this.department,
    this.year,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    return UserModel(
      uid: docId,
      name: map['name'] ?? '',
      role: map['role'] ?? 'student',
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      department: map['department'],
      year: map['year'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'lat': lat,
      'lng': lng,
      'isAvailable': isAvailable,
      'department': department,
      'year': year,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? role,
    double? lat,
    double? lng,
    bool? isAvailable,
    String? department,
    String? year,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      role: role ?? this.role,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isAvailable: isAvailable ?? this.isAvailable,
      department: department ?? this.department,
      year: year ?? this.year,
    );
  }

  bool get isStudent => role == 'student';
  bool get isVolunteer => role == 'volunteer';
}
