// lib/models/leader.dart
class Leader {
  int? id;
  String name;
  String phoneNumber;
  String role;
  int assignedMembersCount;

  Leader({
    this.id,
    required this.name,
    required this.phoneNumber,
    required this.role,
    this.assignedMembersCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'role': role,
      'assignedMembersCount': assignedMembersCount,
    };
  }

  factory Leader.fromMap(Map<String, dynamic> map) {
    return Leader(
      id: map['id'],
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      role: map['role'] ?? '',
      assignedMembersCount: map['assignedMembersCount'] ?? 0,
    );
  }
}