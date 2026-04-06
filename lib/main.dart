import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'wrapper.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully!');
  } catch (e) {
    debugPrint('Failed to initialize Firebase: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
=======
import 'screens/splash_screen.dart';
import 'screens/role_screen.dart';
import 'screens/login_screen.dart';
import 'screens/teacher_dashboard.dart';
import 'screens/generate_qr_screen.dart';
import 'screens/live_attendance_screen.dart';
import 'screens/student_dashboard.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/attendance_success_screen.dart';
import 'screens/attendance_history_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/manage_classes_screen.dart';
import 'screens/class_details_screen.dart';
import 'models/class_model.dart';

void main() {
  runApp(const SmartAttendApp());
}

class SmartAttendApp extends StatelessWidget {
  const SmartAttendApp({Key? key}) : super(key: key);
>>>>>>> e48eb0385cdb47cd3533c1d774fb4d8e536b2cf8

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
<<<<<<< HEAD
      title: 'Smart Attendance',
      theme: AppTheme.darkTheme,
      home: const Wrapper(),
      debugShowCheckedModeBanner: false,
=======
      title: 'SmartAttend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/role': (context) => const RoleScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/teacher_dashboard': (context) => const TeacherDashboard(),
        '/generate_qr': (context) => const GenerateQRScreen(),
        '/live_attendance': (context) => const LiveAttendanceScreen(),
        '/student_dashboard': (context) => const StudentDashboard(),
        '/qr_scanner': (context) => const QRScannerScreen(),
        '/attendance_success': (context) => const AttendanceSuccessScreen(),
        '/attendance_history': (context) => const AttendanceHistoryScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/manage_classes': (context) => const ManageClassesScreen(),
        '/class_details': (context) {
          final cls = ModalRoute.of(context)!.settings.arguments as ClassModel;
          return ClassDetailsScreen(classModel: cls);
        },
      },
>>>>>>> e48eb0385cdb47cd3533c1d774fb4d8e536b2cf8
    );
  }
}
