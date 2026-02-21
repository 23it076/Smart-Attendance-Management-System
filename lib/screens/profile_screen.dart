import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final MockDataService _dataService = MockDataService();
  
  String _userName = 'User';
  String _userEmail = '';
  String _userRole = '';
  String _userId = '';
  String _userPhone = '';
  String _userDepartment = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = _dataService.currentUser;
    if (user != null) {
      setState(() {
        _userName = user.name;
        _userEmail = user.email;
        _userRole = user.role.toString().split('.').last.toUpperCase();
        _userId = user.id; // In real app, might have a separate legible ID
        _userPhone = user.phone;
        _userDepartment = user.department;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: _userRole == 'TEACHER' ? Colors.orange : Colors.blue,
              child: const Icon(Icons.person, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text(
              _userName,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _userEmail,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            _buildInfoCard('Role', _userRole, Icons.badge),
            const SizedBox(height: 16),
            _buildInfoCard('User ID', _userId, Icons.fingerprint),
            const SizedBox(height: 16),
            _buildInfoCard('Department', _userDepartment.isEmpty ? 'Not Set' : _userDepartment, Icons.computer),
            const SizedBox(height: 16),
            _buildInfoCard('Phone', _userPhone.isEmpty ? 'Not Set' : _userPhone, Icons.phone),
            
            const SizedBox(height: 40),
            ElevatedButton.icon(
                onPressed: () {
                _showEditProfileDialog();
              },
              icon: const Icon(Icons.edit, color: Colors.white),
              label: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
             const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                 // Logout
                 _dataService.logout();
                 Navigator.pushNamedAndRemoveUntil(context, '/role', (route) => false);
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Logout', style: TextStyle(color: Colors.red)),
               style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.blue),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final TextEditingController nameController = TextEditingController(text: _userName);
    final TextEditingController emailController = TextEditingController(text: _userEmail);
    final TextEditingController departmentController = TextEditingController(text: _userDepartment);
    final TextEditingController phoneController = TextEditingController(text: _userPhone);

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: departmentController,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                 final name = nameController.text.trim();
                 final email = emailController.text.trim();
                 final department = departmentController.text.trim();
                 final phone = phoneController.text.trim();
                 if (name.isNotEmpty && email.isNotEmpty) {
                    Navigator.pop(context);
                    final success = await _dataService.updateUser(
                      _userId, 
                      name, 
                      email,
                      department: department,
                      phone: phone
                    );
                    if (success) {
                       _loadUserData();
                       ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Profile Updated Successfully')),
                       );
                    } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Failed to update profile')),
                       );
                    }
                 }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
