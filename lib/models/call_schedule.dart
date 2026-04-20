// lib/models/call_schedule.dart
class CallSchedule {
  int? id;
  int leaderId;
  int memberId;
  DateTime scheduledDate;
  String status; // pending, completed, missed
  String? notes;

  CallSchedule({
    this.id,
    required this.leaderId,
    required this.memberId,
    required this.scheduledDate,
    required this.status,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'leaderId': leaderId,
      'memberId': memberId,
      'scheduledDate': scheduledDate.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }

  factory CallSchedule.fromMap(Map<String, dynamic> map) {
    return CallSchedule(
      id: map['id'],
      leaderId: map['leaderId'],
      memberId: map['memberId'],
      scheduledDate: DateTime.parse(map['scheduledDate']),
      status: map['status'] ?? 'pending',
      notes: map['notes'],
    );
  }
}