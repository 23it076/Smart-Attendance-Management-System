import 'dart:async';
import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';
import '../models/user_model.dart';
import '../models/attendance_model.dart';

class LiveAttendanceScreen extends StatefulWidget {
  const LiveAttendanceScreen({Key? key}) : super(key: key);

  @override
  State<LiveAttendanceScreen> createState() => _LiveAttendanceScreenState();
}

class _LiveAttendanceScreenState extends State<LiveAttendanceScreen> {
  final MockDataService _dataService = MockDataService();
  String? _qrToken;
  List<User> _presentStudents = [];
  Timer? _timer;
  AttendanceSession? _session;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _qrToken = args;
      _session = _dataService.getActiveSession(_qrToken!);
      _startPolling();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    if (_qrToken == null) return;
    
    // Poll every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _refreshList();
    });
    _refreshList(); // Initial load
  }

  void _refreshList() {
    if (_qrToken == null) return;
    final studentIds = _dataService.getPresentStudentIds(_qrToken!);
    final students = _dataService.getUsersByIds(studentIds);
    if (mounted) {
      setState(() {
        _presentStudents = students;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_qrToken == null) {
      return const Scaffold(body: Center(child: Text('Error: No Session Token')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Live Attendance')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue.shade50,
            width: double.infinity,
            child: Column(
              children: [
                 Text(
                  _session != null ? 'Active Session' : 'Session Ended',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                const SizedBox(height: 10),
                Text(
                  'Present: ${_presentStudents.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _presentStudents.length,
              itemBuilder: (context, index) {
                final student = _presentStudents[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Text(student.name[0], style: const TextStyle(color: Colors.blue)),
                    ),
                    title: Text(student.name),
                    subtitle: Text(student.email),
                    trailing: const Chip(
                      label: Text('Present', style: TextStyle(color: Colors.white)),
                      backgroundColor: Colors.green,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                 minimumSize: const Size(double.infinity, 50),
                 backgroundColor: Colors.red,
              ),
              onPressed: () {
                _dataService.endSession(_qrToken!);
                Navigator.popUntil(context, ModalRoute.withName('/teacher_dashboard'));
              },
              child: const Text('End Session', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
