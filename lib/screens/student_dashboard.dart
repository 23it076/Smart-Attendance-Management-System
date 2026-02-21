import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  void _showSimulateDialog(BuildContext context) {
    final TextEditingController _controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter QR Token'),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Token'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final token = _controller.text.trim();
              if (token.isNotEmpty) {
                 Navigator.pop(context);
                 // Call service directly or Navigate to success if valid
                 // Ideally we reuse logic, but here we can just update mock service
                 final service = MockDataService();
                 if (service.currentUser != null) {
                    final success = await service.markAttendance(token, service.currentUser!.id);
                    if (success == 'Success') {
                     Navigator.pushNamed(
                        context, 
                        '/attendance_success',
                         arguments: {
                          'date': DateTime.now().toString().split(' ')[0], 
                          'subject': 'Simulated Session'
                        }
                     );
                   } else {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Token')));
                   }
                 }
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              MockDataService().logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Welcome, Student!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/qr_scanner');
                },
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
                label: const Text('Scan QR Code', style: TextStyle(color: Colors.white, fontSize: 18)),
                 style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  _showSimulateDialog(context);
                },
                child: const Text('Simulate Scan (For Testing)'),
              ),
              const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/attendance_history');
              },
              icon: const Icon(Icons.history, color: Colors.white, size: 30),
              label: const Text('My Attendance', style: TextStyle(color: Colors.white, fontSize: 18)),
               style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                 Navigator.pushNamed(context, '/profile');
              },
              icon: const Icon(Icons.person, color: Colors.white, size: 30),
              label: const Text('My Profile', style: TextStyle(color: Colors.white, fontSize: 18)),
               style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
