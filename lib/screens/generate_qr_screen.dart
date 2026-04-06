import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/mock_data_service.dart';
import '../models/class_model.dart';

class GenerateQRScreen extends StatefulWidget {
  const GenerateQRScreen({Key? key}) : super(key: key);

  @override
  State<GenerateQRScreen> createState() => _GenerateQRScreenState();
}

class _GenerateQRScreenState extends State<GenerateQRScreen> {
  final MockDataService _dataService = MockDataService();
  
  ClassModel? selectedClass;
  String? selectedDuration;
  bool isGenerating = false;
  int _secondsRemaining = 0;
  Timer? _timer;
  String? _qrToken;

  List<ClassModel> classes = [];
  final List<String> durations = ['1 Hour', '2 Hours (Lab)', 'Custom/Lab'];
  final TextEditingController _customDurationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedDuration = durations[0]; // Default to 1 Hour
    _loadClasses();
  }

  void _loadClasses() {
    final user = _dataService.currentUser;
    if (user != null) {
      setState(() {
        classes = _dataService.getClassesForTeacher(user.id);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateQR() async {
    if (selectedClass != null && selectedDuration != null) {
      final user = _dataService.currentUser;
      if (user == null) return;

      final token = await _dataService.startSession(selectedClass!.id, user.id);

      int minutes = 60;
      if (selectedDuration == '1 Hour') {
        minutes = 60;
      } else if (selectedDuration == '2 Hours (Lab)') {
        minutes = 120;
      } else if (selectedDuration == 'Custom/Lab') {
        minutes = int.tryParse(_customDurationController.text.trim()) ?? 60;
      }

      setState(() {
        isGenerating = true;
        _qrToken = token;
        _secondsRemaining = 60 * minutes;
      });
      _startTimer();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select all fields')),
      );
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
        // Auto end session
        if (_qrToken != null) {
          _dataService.endSession(_qrToken!);
        }
        setState(() {
          isGenerating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Session expired')),
        );
      }
    });
  }

  String get timerText {
    int minutes = _secondsRemaining ~/ 60;
    int seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generate QR Code')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (classes.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text('No classes found. Please create a class first.', style: TextStyle(color: Colors.red)),
              ),
            DropdownButtonFormField<ClassModel>(
              decoration: const InputDecoration(labelText: 'Select Class', border: OutlineInputBorder()),
              value: selectedClass,
              items: classes.map((ClassModel cls) {
                return DropdownMenuItem<ClassModel>(
                  value: cls, 
                  child: Text('${cls.name} (${cls.subject})'),
                );
              }).toList(),
              onChanged: (newValue) => setState(() => selectedClass = newValue),
            ),
            const SizedBox(height: 16),
             DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Duration', border: OutlineInputBorder()),
              value: selectedDuration,
              items: durations.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) => setState(() => selectedDuration = newValue),
            ),
            if (selectedDuration == 'Custom/Lab') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _customDurationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Manual Minutes (Lab/Special)',
                  hintText: 'e.g., 90',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (!isGenerating)
              ElevatedButton(
                onPressed: classes.isEmpty ? null : _generateQR,
                child: const Text('Generate QR', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            if (isGenerating && _qrToken != null) ...[
              const SizedBox(height: 20),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.blueAccent, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrImageView(
                    data: _qrToken!,
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Time Remaining: $timerText',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                   // Navigate to Live Attendance passing the token
                   Navigator.pushNamed(
                     context, 
                     '/live_attendance',
                     arguments: _qrToken
                   );
                },
                child: const Text('View Live Attendance', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () {
                   _timer?.cancel();
                   _dataService.endSession(_qrToken!);
                   setState(() {
                     isGenerating = false;
                     _qrToken = null;
                   });
                },
                child: const Text('End Session Now'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
