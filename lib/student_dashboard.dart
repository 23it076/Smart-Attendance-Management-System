import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/student/profile_header.dart';
import 'widgets/student/stats_card.dart';
import 'widgets/student/attendance_indicator.dart';
import 'widgets/student/growth_chart.dart';
import 'widgets/student/group_selector.dart';
import 'widgets/student/empty_state.dart';
import 'theme/app_theme.dart';

// ─── Color Constants ────────────────────────────────────────────
const Color _navBackground = AppTheme.surfaceSpace;
const Color _navBgDark = AppTheme.primaryGradientStart;

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  String? _scannedSessionId;
  String? _selectedGroupId;
  int _navIndex = 0;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // ─── QR Scan Detection ──────────────────────────────────────
  void _onDetect(BarcodeCapture capture) async {
    if (_scannedSessionId != null) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        setState(() {
          _scannedSessionId = barcode.rawValue;
          _isScanning = false;
        });

        HapticFeedback.heavyImpact();
        await _recordAttendance(_scannedSessionId!);
        break;
      }
    }
  }

  // ─── Record Attendance ──────────────────────────────────────
  Future<void> _recordAttendance(String qrData) async {
    if (currentUser == null) return;

    List<String> parts = qrData.split('|');
    String sessionId = parts[0];
    String? groupId = parts.length > 1 ? parts[1] : null;
    String? groupName = parts.length > 2 ? parts[2] : null;

    try {
      QuerySnapshot existingRecord = await FirebaseFirestore.instance
          .collection('attendance')
          .where('sessionId', isEqualTo: sessionId)
          .where('studentUid', isEqualTo: currentUser!.uid)
          .get();

      if (!mounted) return;

      if (existingRecord.docs.isNotEmpty) {
        HapticFeedback.vibrate();
        _showSnackBar('You are already marked present', isError: true);
        return;
      }

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .get();

      String name = "Unknown Student";
      if (userDoc.exists && userDoc.data() != null) {
        name = userDoc.get('name') ?? currentUser!.email ?? 'Unknown Student';
      }

      await FirebaseFirestore.instance.collection('attendance').add({
        'studentName': name,
        'studentUid': currentUser!.uid,
        'sessionId': sessionId,
        'groupId': groupId,
        'groupName': groupName,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      HapticFeedback.heavyImpact();
      _showSuccessDialog();
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error recording attendance', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: AppTheme.surfaceSpace,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? AppTheme.errorRed : AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.successGreen.withOpacity(0.1),
                    const Color(0xFF66BB6A).withOpacity(0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppTheme.successGreen, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              'Attendance Marked!',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        content: Text(
          'You have been successfully checked in.',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(color: AppTheme.textSubtle, fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyanVariant,
                foregroundColor: AppTheme.accentCyan,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(context),
              child: Text('Awesome!',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      ),
    );
  }

  // ─── Edit Profile ───────────────────────────────────────────
  Future<void> _editProfile(
      String currentName, String currentStudentId, String currentDepartment) async {
    final TextEditingController nameController =
        TextEditingController(text: currentName);
    final TextEditingController idController =
        TextEditingController(text: currentStudentId);
    final TextEditingController deptController =
        TextEditingController(text: currentDepartment);
    bool isLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
              title: Text('Edit Profile',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold, fontSize: 20)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(nameController, 'Full Name',
                        Icons.person_outline_rounded),
                    const SizedBox(height: 14),
                    _buildTextField(
                        idController, 'Student ID', Icons.badge_outlined),
                    const SizedBox(height: 14),
                    _buildTextField(
                        deptController, 'Department', Icons.domain_rounded),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel',
                      style: TextStyle(color: AppTheme.textSubtle)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentCyan,
                    foregroundColor: AppTheme.surfaceSpace,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameController.text.trim().isEmpty) return;
                          setState(() => isLoading = true);
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(currentUser!.uid)
                                .update({
                              'name': nameController.text.trim(),
                              'studentId': idController.text.trim(),
                              'department': deptController.text.trim(),
                            });
                            if (context.mounted) {
                              Navigator.pop(context);
                              HapticFeedback.lightImpact();
                              _showSnackBar('Profile updated successfully!');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              _showSnackBar('Failed to update profile.',
                                  isError: true);
                            }
                          } finally {
                            if (mounted) setState(() => isLoading = false);
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: AppTheme.surfaceSpace, strokeWidth: 2),
                        )
                      : Text('Save',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppTheme.textSubtle),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: BorderSide(color: AppTheme.primaryGradientEnd),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: BorderSide(color: AppTheme.primaryGradientEnd),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: const BorderSide(color: AppTheme.accentCyan, width: 1.5),
        ),
        prefixIcon: Icon(icon, color: AppTheme.accentCyan, size: 20),
        filled: true,
        fillColor: AppTheme.backgroundSpace,
      ),
    );
  }

  // ─── Start QR Scan ──────────────────────────────────────────
  Future<void> _startScan() async {
    if (kIsWeb) {
      setState(() {
        _scannedSessionId = null;
        _isScanning = true;
      });
      return;
    }

    final status = await Permission.camera.request();
    if (status.isGranted) {
      setState(() {
        _scannedSessionId = null;
        _isScanning = true;
      });
    } else {
      _showSnackBar('Camera permission required to scan QR code',
          isError: true);
    }
  }

  // ─── Compute Growth Chart Data ──────────────────────────────
  Map<DateTime, int> _computeGrowthData(List<QueryDocumentSnapshot> docs) {
    final Map<DateTime, int> dailyCounts = {};
    final now = DateTime.now();

    for (var doc in docs) {
      var data = doc.data() as Map<String, dynamic>;
      Timestamp? ts = data['timestamp'] as Timestamp?;
      if (ts == null) continue;
      DateTime date = ts.toDate().toLocal();
      if (now.difference(date).inDays > 30) continue;

      DateTime dayKey = DateTime(date.year, date.month, date.day);
      dailyCounts[dayKey] = (dailyCounts[dayKey] ?? 0) + 1;
    }

    return dailyCounts;
  }

  // ─── Calculate Attendance Percentage ────────────────────────
  Future<double> _calculateAttendancePercentage(int totalPresent) async {
    if (totalPresent == 0) return 0.0;
    try {
      QuerySnapshot attSnapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .where('studentUid', isEqualTo: currentUser!.uid)
          .get();

      Set<String> groupIds = {};
      for (var doc in attSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        if (data['groupId'] != null) {
          groupIds.add(data['groupId']);
        }
      }

      if (groupIds.isEmpty) return 100.0;

      int totalClassesHeld = 0;
      for (String gId in groupIds) {
        DocumentSnapshot groupDoc =
            await FirebaseFirestore.instance.collection('groups').doc(gId).get();
        if (groupDoc.exists) {
          totalClassesHeld +=
              (groupDoc.data() as Map<String, dynamic>)['totalClassesHeld']
                      as int? ??
                  0;
        }
      }

      if (totalClassesHeld == 0) return 100.0;
      return (totalPresent / totalClassesHeld) * 100;
    } catch (e) {
      return 0.0;
    }
  }

  // ─── Build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Student Dashboard',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: AppTheme.surfaceSpace,
            fontSize: 20,
            letterSpacing: -0.3,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSpace.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded,
                  color: AppTheme.surfaceSpace, size: 20),
              onPressed: () => FirebaseAuth.instance.signOut(),
              tooltip: 'Logout',
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_navBackground, _navBgDark],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: _isScanning ? _buildScanner() : _buildDashboard(),
        ),
      ),
      // ─── Bottom Navigation with Centered FAB ────────────────
      bottomNavigationBar: _isScanning
          ? null
          : Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceSpace,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: _navIndex,
                onTap: (idx) {
                  if (idx == 2) {
                    // Scan FAB placeholder index — skip
                    return;
                  }
                  setState(() => _navIndex = idx);
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppTheme.surfaceSpace,
                selectedItemColor: AppTheme.accentCyan,
                unselectedItemColor: AppTheme.textSubtle,
                selectedLabelStyle: GoogleFonts.outfit(
                    fontSize: 11, fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.outfit(
                    fontSize: 11, fontWeight: FontWeight.w500),
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.history_rounded),
                    label: 'History',
                  ),
                  BottomNavigationBarItem(
                    icon: SizedBox.shrink(), // placeholder for FAB
                    label: '',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    label: 'Profile',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings_outlined),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
      floatingActionButton: _isScanning
          ? null
          : Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentCyanVariant.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                onPressed: _startScan,
                backgroundColor: AppTheme.accentCyanVariant,
                elevation: 0,
                icon: const Icon(Icons.qr_code_scanner_rounded,
                    color: AppTheme.accentCyan, size: 24),
                label: Text('Check-In', 
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold, 
                        color: AppTheme.accentCyan)),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  // ─── Scanner View ───────────────────────────────────────────
  Widget _buildScanner() {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border:
                  Border.all(color: AppTheme.surfaceSpace.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: MobileScanner(onDetect: _onDetect),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.surfaceSpace,
                foregroundColor: AppTheme.accentCyan,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.buttonRadius)),
                elevation: 0,
              ),
              icon: const Icon(Icons.close_rounded),
              label: Text('Cancel Scan',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              onPressed: () => setState(() => _isScanning = false),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Main Dashboard View ────────────────────────────────────
  Widget _buildDashboard() {
    if (currentUser == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('attendance')
              .where('studentUid', isEqualTo: currentUser!.uid)
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, attendanceSnapshot) {
            final allDocs = attendanceSnapshot.data?.docs ?? [];

            // Extract unique groups for the selector
            final Map<String, String> groupMap = {};
            for (var doc in allDocs) {
              var data = doc.data() as Map<String, dynamic>;
              if (data['groupId'] != null && data['groupName'] != null) {
                groupMap[data['groupId']] = data['groupName'];
              }
            }
            final groups = groupMap.entries
                .map((e) => {'id': e.key, 'name': e.value})
                .toList();

            // Filter docs by selected group
            final filteredDocs = _selectedGroupId == null
                ? allDocs
                : allDocs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    return data['groupId'] == _selectedGroupId;
                  }).toList();

            final totalPresent = filteredDocs.length;
            final growthData = _computeGrowthData(filteredDocs);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header
                  StudentProfileHeader(
                    currentUser: currentUser,
                    onEdit: _editProfile,
                  ),
                  const SizedBox(height: 24),

                  // Attendance Circular Indicator (Top Card)
                  FutureBuilder<double>(
                    future: _calculateAttendancePercentage(totalPresent),
                    builder: (context, pctSnapshot) {
                      return AttendanceIndicator(
                        percentage: pctSnapshot.data ?? 0.0,
                        isLoading: pctSnapshot.connectionState ==
                            ConnectionState.waiting,
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Group Selector
                  if (groups.isNotEmpty) ...[
                    GroupSelector(
                      groups: groups,
                      selectedGroupId: _selectedGroupId,
                      onGroupSelected: (id) =>
                          setState(() => _selectedGroupId = id),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: StudentStatsCard(
                          icon: Icons.check_circle_outline_rounded,
                          title: 'Classes Attended',
                          value: totalPresent.toString(),
                          accentColor: AppTheme.accentCyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StudentStatsCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'Active Subjects',
                          value: groupMap.length.toString(),
                          accentColor: AppTheme.accentCyanVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Growth Chart
                  GrowthChart(
                    attendanceData: growthData,
                    isLoading: attendanceSnapshot.connectionState ==
                        ConnectionState.waiting,
                  ),
                  const SizedBox(height: 20),

                  // Recent Attendance Log
                  _buildRecentLog(filteredDocs.take(5).toList()),
                ],
              ),
            );
          },
        );
      },
    );
  }


  // ─── Recent Attendance Log ──────────────────────────────────
  Widget _buildRecentLog(List<QueryDocumentSnapshot> recentLogs) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceSpace,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: AppTheme.backgroundSpace,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24)),
              border:
                  Border(bottom: BorderSide(color: AppTheme.primaryGradientStart)),
            ),
            child: Row(
              children: [
                const Icon(Icons.history_rounded,
                    color: AppTheme.accentCyan, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Recent Classes',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textWhite,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Last ${recentLogs.length}',
                    style: GoogleFonts.outfit(
                      color: AppTheme.accentCyan,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content
          if (recentLogs.isEmpty)
            const StudentEmptyState(
              title: 'No classes attended yet',
              subtitle: 'Scan a QR code to mark your first attendance!',
              icon: Icons.school_rounded,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: recentLogs.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 76,
                endIndent: 20,
                color: AppTheme.primaryGradientStart,
              ),
              itemBuilder: (context, index) {
                var data =
                    recentLogs[index].data() as Map<String, dynamic>;
                Timestamp? ts = data['timestamp'] as Timestamp?;
                DateTime date = ts?.toDate() ?? DateTime.now();
                String formattedDate =
                    DateFormat('MMM dd, yyyy').format(date.toLocal());
                String formattedTime =
                    DateFormat('hh:mm a').format(date.toLocal());

                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.accentCyan, AppTheme.accentCyanVariant],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentCyan.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.verified_rounded,
                            color: AppTheme.surfaceSpace, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['groupName'] ?? 'Attendance Logged',
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Colors.grey.shade900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    size: 12, color: AppTheme.textSubtle),
                                const SizedBox(width: 4),
                                Text(
                                  formattedDate,
                                  style: GoogleFonts.outfit(
                                      color: AppTheme.textSubtle,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formattedTime,
                            style: GoogleFonts.outfit(
                              color: AppTheme.textSubtle,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Present',
                              style: GoogleFonts.outfit(
                                color: AppTheme.successGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
