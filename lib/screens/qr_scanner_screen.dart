import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/mock_data_service.dart';
import '../models/attendance_model.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _hasScanned = false;
  final MobileScannerController controller = MobileScannerController();
  final MockDataService _dataService = MockDataService();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _processCode(String code) async {
    if (_hasScanned) return;
    setState(() {
      _hasScanned = true;
    });

    // Mark attendance
    final user = _dataService.currentUser;
    if (user != null) {
      final result = await _dataService.markAttendance(code.trim(), user.id);
      
      if (result == 'Success' || result == 'Already marked present') {
        // Find session for details
        final sessionId = _dataService.getActiveSession(code.trim())?.id ?? 
                        _dataService.getStudentHistory(user.id).lastWhere((r) => true, orElse: () => AttendanceRecord(id: '', sessionId: '', classId: '', studentId: '', date: DateTime.now(), status: AttendanceStatus.late)).sessionId;
        
        String subjectName = 'Verified Session';
        
        // Try to find subject from session or history
        final sessionObj = _dataService.getActiveSession(code.trim());
        if (sessionObj != null) {
          final classInfo = _dataService.getClassById(sessionObj.classId);
          if (classInfo != null) subjectName = classInfo.subject;
        }

        if (mounted) {
           Navigator.pushReplacementNamed(
            context, 
            '/attendance_success',
            arguments: {
              'date': DateTime.now().toString().split(' ')[0], 
              'subject': subjectName,
              'time': TimeOfDay.now().format(context),
              'status': 'Present'
            }
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result),
              backgroundColor: Colors.red,
            ),
          );
          // Allow scanning again after delay
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              setState(() {
                _hasScanned = false;
              });
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _processCode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: 2,
                      width: 230,
                      color: Colors.red,
                    ),
                  )
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Text(
              'Align the QR code within the frame to scan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16, 
                color: Colors.white, 
                shadows: [Shadow(blurRadius: 4, color: Colors.black)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
