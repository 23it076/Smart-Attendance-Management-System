
enum AttendanceStatus { present, absent, late }

class AttendanceRecord {
  final String id;
  final String sessionId;
  final String classId;
  final String studentId;
  final DateTime date;
  final AttendanceStatus status;

  AttendanceRecord({
    required this.id,
    required this.sessionId,
    required this.classId,
    required this.studentId,
    required this.date,
    required this.status,
  });
}

class AttendanceSession {
  final String id;
  final String classId;
  final String teacherId;
  final DateTime startTime;
  final bool isActive;
  final String qrToken; // Logic to validate QR scan

  AttendanceSession({
    required this.id,
    required this.classId,
    required this.teacherId,
    required this.startTime,
    required this.isActive,
    required this.qrToken,
  });
}
