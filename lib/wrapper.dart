import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_screen.dart';
import 'student_dashboard.dart';
import 'teacher_dashboard.dart';

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return RoleBasedRouter(uid: snapshot.data!.uid);
        } else {
          return const AuthScreen();
        }
      },
    );
  }
}

class RoleBasedRouter extends StatefulWidget {
  final String uid;

  const RoleBasedRouter({super.key, required this.uid});

  @override
  State<RoleBasedRouter> createState() => _RoleBasedRouterState();
}

class _RoleBasedRouterState extends State<RoleBasedRouter> {
  String? _role;
  bool _isLoading = true;
  String _errorMsg = "";

  @override
  void initState() {
    super.initState();
    _fetchRole();
  }

  Future<void> _fetchRole() async {
    try {
      // Retry mechanism to guarantee we fetch the document after it's created
      for (int i = 0; i < 4; i++) {
        DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data() as Map<String, dynamic>;
          if (data.containsKey('role')) {
            if (mounted) {
              setState(() {
                _role = data['role'] as String?;
                _isLoading = false;
              });
            }
            return;
          }
        }
        await Future.delayed(const Duration(seconds: 1));
      }
      if (mounted) {
        setState(() {
          _errorMsg = "Role not found in database.";
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching role: $e");
      if (mounted) {
        setState(() {
          _errorMsg = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Fetching your profile..."),
            ],
          ),
        ),
      );
    }

    if (_role == 'Teacher') {
      return const TeacherDashboard();
    } else if (_role == 'Student') {
      return const StudentDashboard();
    }

    // Error fallback
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Error loading role, or role is missing.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: Text('Details: $_errorMsg', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Logout and try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
