
import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';
import '../models/attendance_model.dart';

class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal() {
    _seedData();
  }

  final Uuid _uuid = const Uuid();

  // In-memory storage
  final List<User> _users = [];
  final List<ClassModel> _classes = [];
  final List<AttendanceSession> _activeSessions = [];
  final List<AttendanceRecord> _attendanceRecords = [];

  User? _currentUser;
  User? get currentUser => _currentUser;

  void _seedData() {
    // Seed some users
    _users.add(User(
      id: 'teacher1',
      name: 'John Teacher',
      email: 'teacher@test.com',
      password: 'password',
      role: UserRole.teacher,
    ));
    _users.add(User(
      id: 'student1',
      name: 'Alice Student',
      email: 'student@test.com',
      password: 'password',
      role: UserRole.student,
      department: 'Computer Science',
      phone: '1234567890',
    ));

    // Seed some classes
    _classes.add(ClassModel(
      id: 'class1',
      name: 'Math 101',
      subject: 'Mathematics',
      teacherId: 'teacher1',
      studentIds: ['student1'],
    ));
  }

  // --- Auth Methods ---

  Future<User?> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final user = _users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      _currentUser = user;
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<bool> register(String name, String email, String password, UserRole role) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (_users.any((u) => u.email == email)) {
      return false; // User already exists
    }
    _users.add(User(
      id: _uuid.v4(),
      name: name,
      email: email,
      password: password,
      role: role,
    ));
    return true;
  }

  Future<bool> updateUser(String id, String name, String email, {String? department, String? phone}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _users.indexWhere((u) => u.id == id);
    if (index != -1) {
      final oldUser = _users[index];
      _users[index] = User(
        id: oldUser.id,
        name: name,
        email: email,
        password: oldUser.password,
        role: oldUser.role,
        department: department ?? oldUser.department,
        phone: phone ?? oldUser.phone,
      );
      // Update current user if it's the same person
      if (_currentUser?.id == id) {
        _currentUser = _users[index];
      }
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
  }

  // --- Class Methods ---

  List<ClassModel> getClassesForTeacher(String teacherId) {
    return _classes.where((c) => c.teacherId == teacherId).toList();
  }
  
  List<ClassModel> getClassesForStudent(String studentId) {
     return _classes.where((c) => c.studentIds.contains(studentId)).toList();
  }

  Future<void> createClass(String name, String subject, String teacherId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _classes.add(ClassModel(
      id: _uuid.v4(),
      name: name,
      subject: subject,
      teacherId: teacherId,
      studentIds: [], // Initially empty
    ));
  }

  ClassModel? getClassById(String id) {
    try {
      return _classes.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // --- Student Management ---

  List<User> getAllStudents() {
    return _users.where((u) => u.role == UserRole.student).toList();
  }

  Future<bool> enrollStudentInClass(String classId, String studentId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _classes.indexWhere((c) => c.id == classId);
    if (index != -1) {
      final cls = _classes[index];
      if (!cls.studentIds.contains(studentId)) {
        cls.studentIds.add(studentId);
        return true;
      }
    }
    return false;
  }

  Future<bool> unenrollStudentFromClass(String classId, String studentId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _classes.indexWhere((c) => c.id == classId);
    if (index != -1) {
      final cls = _classes[index];
      if (cls.studentIds.contains(studentId)) {
        cls.studentIds.remove(studentId);
        return true;
      }
    }
    return false;
  }

  // --- Attendance Session Methods ---

  Future<String> startSession(String classId, String teacherId) async {
    final sessionId = _uuid.v4();
    final qrToken = _uuid.v4(); // Simple token for now
    
    // Deactivate previous sessions for this class and teacher
    _activeSessions.removeWhere((s) => s.classId == classId && s.teacherId == teacherId && s.isActive);
    
    _activeSessions.add(AttendanceSession(
      id: sessionId,
      classId: classId,
      teacherId: teacherId,
      startTime: DateTime.now(),
      isActive: true,
      qrToken: qrToken,
    ));
    
    return qrToken;
  }
  
  AttendanceSession? getActiveSession(String qrToken) {
    try {
      final trimmedToken = qrToken.trim();
      return _activeSessions.firstWhere((s) => s.qrToken.trim() == trimmedToken && s.isActive);
    } catch (e) {
      return null;
    }
  }
  
  void endSession(String qrToken) {
     final sessionIndex = _activeSessions.indexWhere((s) => s.qrToken == qrToken);
     if (sessionIndex != -1) {
       // Ideally we would create a new object with isActive: false
       // But for mock list, we can just remove or 'update' if we had mutable models.
       // Let's create a new list with updated status.
       final old = _activeSessions[sessionIndex];
       _activeSessions[sessionIndex] = AttendanceSession(
         id: old.id,
         classId: old.classId,
         teacherId: old.teacherId,
         startTime: old.startTime,
         isActive: false,
         qrToken: old.qrToken
       );
     }
  }

  // --- Marking Attendance ---

  Future<String> markAttendance(String qrToken, String studentId) async {
    final session = getActiveSession(qrToken);
    if (session == null) {
      // Check if it exists but is inactive
      final inactiveSession = _activeSessions.any((s) => s.qrToken.trim() == qrToken.trim() && !s.isActive);
      return inactiveSession ? 'Session has expired' : 'Invalid QR Code';
    }

    // Check if already marked
    if (_attendanceRecords.any((r) => r.sessionId == session.id && r.studentId == studentId)) {
      return 'Already marked present';
    }

    _attendanceRecords.add(AttendanceRecord(
      id: _uuid.v4(),
      sessionId: session.id,
      classId: session.classId,
      studentId: studentId,
      date: DateTime.now(),
      status: AttendanceStatus.present,
    ));
    
    return 'Success';
  }

  List<String> getPresentStudentIds(String qrToken) {
     final session = _activeSessions.firstWhere((s) => s.qrToken == qrToken, orElse: () => 
         AttendanceSession(id: '', classId: '', teacherId: '', startTime: DateTime.now(), isActive: false, qrToken: '')
     );
     if (session.id.isEmpty) return [];
     
     return _attendanceRecords
         .where((r) => r.sessionId == session.id)
         .map((r) => r.studentId)
         .toList();
  }
  
  // Helper to get user names from IDs
  List<User> getUsersByIds(List<String> ids) {
    return _users.where((u) => ids.contains(u.id)).toList();
  }

  List<AttendanceRecord> getStudentHistory(String studentId) {
    return _attendanceRecords.where((r) => r.studentId == studentId).toList();
  }

  // Statistics
  Map<String, dynamic> getAttendanceStats(String studentId) {
    final history = getStudentHistory(studentId);
    final total = history.length; // In real app, total would be total sessions held for their classes
    final present = history.where((r) => r.status == AttendanceStatus.present).length;
    final percentage = total == 0 ? 0.0 : (present / total * 100);

    return {
      'total': total,
      'present': present,
      'percentage': percentage,
    };
  }

  List<Map<String, dynamic>> getSubjectWiseAttendance(String studentId) {
    final history = getStudentHistory(studentId);
    final myClasses = getClassesForStudent(studentId);
    
    List<Map<String, dynamic>> subjectStats = [];
    
    for (var cls in myClasses) {
      final classRecords = history.where((r) => r.classId == cls.id).toList();
      final present = classRecords.where((r) => r.status == AttendanceStatus.present).length;
      final total = classRecords.length; // Again, simplified. Should be total sessions for this class.
       
      subjectStats.add({
        'subject': cls.subject,
        'code': cls.name,
        'present': present,
        'total': total,
        'percentage': total == 0 ? 0.0 : (present / total * 100),
      });
    }
    return subjectStats;
  }
  // Teacher Analytics
  List<Map<String, dynamic>> getClassStatsForTeacher(String teacherId) {
    final myClasses = getClassesForTeacher(teacherId);
    List<Map<String, dynamic>> stats = [];

    for (var cls in myClasses) {
      // Find all sessions for this class
      final classRecords = _attendanceRecords.where((r) => r.classId == cls.id).toList();
      
      // Calculate total unique sessions held for this class
      final sessionIds = classRecords.map((r) => r.sessionId).toSet();
      final totalSessions = sessionIds.length;
      
      // Total potential attendance (sessions * students)
      final totalStudents = cls.studentIds.length;
      final expectedAttendance = totalSessions * totalStudents;
      
      final actualAttendance = classRecords.where((r) => r.status == AttendanceStatus.present).length;
      
      final percentage = expectedAttendance == 0 ? 0.0 : (actualAttendance / expectedAttendance * 100);

      stats.add({
        'className': cls.name,
        'subject': cls.subject,
        'totalSessions': totalSessions,
        'studentCount': totalStudents,
        'avgAttendance': percentage,
      });
    }
    return stats;
  }
}
