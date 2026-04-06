import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({Key? key}) : super(key: key);

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final MockDataService _dataService = MockDataService();
  String _userName = 'Teacher';

  @override
  void initState() {
    super.initState();
    // Update name from service
    if (_dataService.currentUser != null) {
      _userName = _dataService.currentUser!.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _dataService.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             Text(
              'Welcome, $_userName!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            _DashboardButton(
              title: 'Generate QR Code',
              icon: Icons.qr_code,
              onPressed: () {
                Navigator.pushNamed(context, '/generate_qr');
              },
            ),
            const SizedBox(height: 20),
            _DashboardButton(
              title: 'Manage Classes',
              icon: Icons.class_,
              onPressed: () {
                Navigator.pushNamed(context, '/manage_classes');
              },
            ),
            const SizedBox(height: 20),
            _DashboardButton(
              title: 'View Attendance',
              icon: Icons.list_alt,
              onPressed: () {
                Navigator.pushNamed(context, '/attendance_history');
              },
            ),
            
            const SizedBox(height: 20),
            _DashboardButton(
              title: 'My Profile',
              icon: Icons.person,
              onPressed: () {
                 Navigator.pushNamed(context, '/profile');
              },
            ),
           
          ],
        ),
      ),
    );
  }
}

class _DashboardButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onPressed;

  const _DashboardButton({
    Key? key,
    required this.title,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        textStyle: const TextStyle(fontSize: 18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
