import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart' as csv_pkg;
import 'package:universal_html/html.dart' as html;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/teacher/profile_header.dart';
import 'widgets/teacher/stats_card.dart';
import 'widgets/teacher/live_session_monitor.dart';
import 'widgets/teacher/sort_filter.dart';
import 'widgets/teacher/action_buttons.dart';
import 'widgets/teacher/empty_state.dart';
import 'theme/app_theme.dart';

// ─── Color Constants ────────────────────────────────────────────
const Color _navBgDark = AppTheme.primaryGradientStart; // Mapped

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard>
    with SingleTickerProviderStateMixin {
  String? _currentSessionId;
  String? _selectedGroupId;
  String? _selectedGroupName;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  late TabController _tabController;

  // Sort & Filter state
  SortOption _sortOption = SortOption.time;
  SortDirection _sortDirection = SortDirection.descending;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ─── Start Class Session ────────────────────────────────────
  Future<void> _startClass() async {
    if (_selectedGroupId == null) {
      _showSnackBar('Please select a class group first', isError: true);
      return;
    }

    HapticFeedback.heavyImpact();

    setState(() {
      _currentSessionId = DateTime.now().millisecondsSinceEpoch.toString();
    });

    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(_selectedGroupId)
          .update({
        'totalClassesHeld': FieldValue.increment(1),
      });
    } catch (e) {
      _showSnackBar('Error updating class count: $e', isError: true);
    }
  }

  // ─── Export Attendance ──────────────────────────────────────
  Future<void> _exportAttendance() async {
    if (_currentSessionId == null) return;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .where('sessionId', isEqualTo: _currentSessionId)
          .orderBy('timestamp', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        _showSnackBar('No attendance records to export.', isError: true);
        return;
      }

      List<List<dynamic>> rows = [];
      rows.add(["Student Name", "Time", "Status"]);

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String studentName = data['studentName'] ?? 'Unknown';
        DateTime time =
            (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
        String formattedTime = DateFormat('hh:mm:ss a').format(time.toLocal());
        rows.add([studentName, formattedTime, "Present"]);
      }

      String csvData = csv_pkg.ListToCsvConverter().convert(rows);

      if (kIsWeb) {
        final bytes = utf8.encode(csvData);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..style.display = 'none'
          ..download = 'attendance_$_currentSessionId.csv';
        html.document.body!.children.add(anchor);
        anchor.click();
        html.document.body!.children.remove(anchor);
        html.Url.revokeObjectUrl(url);
        HapticFeedback.lightImpact();
        _showSnackBar('Report downloaded successfully.');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/attendance_$_currentSessionId.csv';
        final file = File(path);
        await file.writeAsString(csvData);
        await Share.shareXFiles([XFile(path)], text: 'Attendance Report');
      }
    } catch (e) {
      _showSnackBar('Failed to export data.', isError: true);
    }
  }

  // ─── End Class Session ──────────────────────────────────────
  void _endClass() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.stop_circle_rounded,
                  color: AppTheme.errorRed, size: 36),
            ),
            const SizedBox(height: 12),
            Text('End Session?',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        content: Text(
          'Are you sure you want to stop accepting attendance?',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(color: Colors.grey.shade600, fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.outfit(
                    color: AppTheme.textSubtle, fontSize: 15)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
              foregroundColor: AppTheme.surfaceSpace,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              setState(() {
                _currentSessionId = null;
              });
            },
            child: Text('End Class',
                style:
                    GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      ),
    );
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

  // ─── Edit Profile ───────────────────────────────────────────
  Future<void> _editProfile(
      String currentName, String currentSubject, String currentFacultyId) async {
    final TextEditingController nameController =
        TextEditingController(text: currentName);
    final TextEditingController subjectController =
        TextEditingController(text: currentSubject);
    final TextEditingController idController =
        TextEditingController(text: currentFacultyId);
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
                        idController, 'Faculty ID', Icons.badge_outlined),
                    const SizedBox(height: 14),
                    _buildTextField(subjectController,
                        'Subject Specialization', Icons.menu_book_rounded),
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
                          if (nameController.text.trim().isEmpty ||
                              subjectController.text.trim().isEmpty) return;
                          setState(() => isLoading = true);
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(currentUser!.uid)
                                .update({
                              'name': nameController.text.trim(),
                              'subject': subjectController.text.trim(),
                              'facultyId': idController.text.trim(),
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

  // ─── Create Group Dialog ──────────────────────────────────
  Future<void> _showCreateGroupDialog() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController subjectController = TextEditingController();
    bool isLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.surfaceSpace,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
              title: Text('Create Class Group',
                  style: GoogleFonts.outfit(
                      color: AppTheme.textWhite,
                      fontWeight: FontWeight.bold, fontSize: 20)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(nameController, 'Group Name',
                        Icons.class_rounded),
                    const SizedBox(height: 14),
                    _buildTextField(subjectController,
                        'Subject', Icons.menu_book_rounded),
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
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameController.text.trim().isEmpty ||
                              subjectController.text.trim().isEmpty) return;
                          setState(() => isLoading = true);
                          try {
                            await FirebaseFirestore.instance
                                .collection('groups')
                                .add({
                              'name': nameController.text.trim(),
                              'subject': subjectController.text.trim(),
                              'teacherUid': currentUser!.uid,
                              'createdAt': FieldValue.serverTimestamp(),
                              'totalClassesHeld': 0,
                            });
                            if (context.mounted) {
                              Navigator.pop(context);
                              HapticFeedback.lightImpact();
                              _showSnackBar('Group created successfully!');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              _showSnackBar('Failed to create group.',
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
                              color: AppTheme.backgroundSpace, strokeWidth: 2),
                        )
                      : Text('Create',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.backgroundSpace)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── View All Attendance Dialog ─────────────────────────────
  void _viewAllAttendanceDialog(String groupId, String groupName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
          title: Text('Attendance: $groupName',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold, fontSize: 18)),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance
                  .collection('attendance')
                  .where('groupId', isEqualTo: groupId)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.accentCyan, strokeWidth: 3));
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const TeacherEmptyState(
                    title: 'No Records',
                    subtitle:
                        'No attendance records found for this group.',
                    icon: Icons.assignment_outlined,
                  );
                }

                Map<String, int> studentAttendance = {};
                for (var doc in snapshot.data!.docs) {
                  var data = doc.data() as Map<String, dynamic>;
                  String studentName = data['studentName'] ?? 'Unknown';
                  studentAttendance[studentName] =
                      (studentAttendance[studentName] ?? 0) + 1;
                }

                return ListView.builder(
                  itemCount: studentAttendance.length,
                  itemBuilder: (context, index) {
                    String studentName =
                        studentAttendance.keys.elementAt(index);
                    int count =
                        studentAttendance.values.elementAt(index);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundSpace,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // ─── Present/Absent icon ───
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: count > 0
                                  ? AppTheme.successGreen.withOpacity(0.1)
                                  : AppTheme.errorRed.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              count > 0
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: count > 0
                                  ? AppTheme.successGreen
                                  : AppTheme.errorRed,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(studentName,
                                style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.accentCyan.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$count Present',
                              style: GoogleFonts.outfit(
                                color: AppTheme.accentCyan,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close',
                  style: TextStyle(color: AppTheme.textSubtle)),
            ),
          ],
        );
      },
    );
  }

  // ─── Build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Teacher Dashboard',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.accentCyan, _navBgDark],
                stops: [0.0, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Profile Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 8.0),
                    child: TeacherProfileHeader(
                      currentUser: currentUser,
                      onEdit: _editProfile,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Main Content Area
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppTheme.backgroundSpace,
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(28)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          // Tab Bar
                          _buildTabBar(),
                          // Tab Views
                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildSessionTab(),
                                _buildGroupsOverviewTab(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Tab Bar ────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryGradientStart,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppTheme.accentCyan,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentCyan.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppTheme.surfaceSpace,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w500, fontSize: 14),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sensors_rounded, size: 18),
                SizedBox(width: 6),
                Text('Live Session'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.grid_view_rounded, size: 18),
                SizedBox(width: 6),
                Text('Class Overview'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Session Tab ────────────────────────────────────────────
  Widget _buildSessionTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            // Stats Row
            _buildStatsRow(),
            const SizedBox(height: 16),
            // Session Controls
            _buildSessionControls(),
            const SizedBox(height: 16),
            // Live Dashboard Section
            _buildLiveDashboardSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─── Class Overview Grid Tab ────────────────────────────────
  Widget _buildGroupsOverviewTab() {
    if (currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('groups')
          .where('teacherUid', isEqualTo: currentUser!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: AppTheme.accentCyan, strokeWidth: 3),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.class_rounded,
                      color: AppTheme.accentCyan, size: 48),
                ),
                const SizedBox(height: 16),
                Text('No Class Groups Yet',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppTheme.textWhite)),
                const SizedBox(height: 8),
                Text('Create groups to see them here',
                    style: GoogleFonts.outfit(
                        color: AppTheme.textSubtle, fontSize: 14)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _showCreateGroupDialog,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create New Group'),
                ),
              ],
            ),
          );
        }

        final groups = snapshot.data!.docs;

        return LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      '${groups.length} Class Groups',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppTheme.textWhite,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        final doc = groups[index];
                        final data =
                            doc.data() as Map<String, dynamic>;
                        final groupName =
                            data['name'] ?? 'Unknown';
                        final subject =
                            data['subject'] ?? 'No Subject';
                        final totalClasses =
                            data['totalClassesHeld'] as int? ?? 0;
                        final isLive =
                            _currentSessionId != null &&
                                _selectedGroupId == doc.id;

                        return _buildClassCard(
                          groupName: groupName,
                          subject: subject,
                          groupId: doc.id,
                          totalClasses: totalClasses,
                          isLive: isLive,
                          onTap: () => _viewAllAttendanceDialog(
                              doc.id, groupName),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── Class Card with Live Badge ─────────────────────────────
  Widget _buildClassCard({
    required String groupName,
    required String subject,
    required String groupId,
    required int totalClasses,
    required bool isLive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceSpace,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          boxShadow: AppTheme.subtleShadow,
          border: isLive
              ? Border.all(color: AppTheme.successGreen, width: 2)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: icon + live badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.accentCyan, AppTheme.accentCyanVariant],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.school_rounded,
                        color: AppTheme.surfaceSpace, size: 20),
                  ),
                  if (isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.successGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppTheme.successGreen.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppTheme.successGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LIVE',
                            style: GoogleFonts.outfit(
                              color: AppTheme.successGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // Subject name
              Text(
                subject,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: AppTheme.textWhite,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Group name
              Text(
                groupName,
                style: GoogleFonts.outfit(
                  color: AppTheme.textSubtle,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              // Bottom: Group ID chip + classes count
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'ID: ${groupId.substring(0, groupId.length > 6 ? 6 : groupId.length)}',
                      style: GoogleFonts.outfit(
                        color: AppTheme.accentCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$totalClasses cls',
                    style: GoogleFonts.outfit(
                      color: AppTheme.textSubtle,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Stats Row ──────────────────────────────────────────────
  Widget _buildStatsRow() {
    if (currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('groups')
          .where('teacherUid', isEqualTo: currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final groups = snapshot.data?.docs ?? [];
        int totalClasses = 0;
        for (var g in groups) {
          var data = g.data() as Map<String, dynamic>;
          totalClasses += (data['totalClassesHeld'] as int?) ?? 0;
        }

        return Row(
          children: [
            Expanded(
              child: TeacherStatsCard(
                icon: Icons.school_rounded,
                title: 'Total Groups',
                value: groups.length.toString(),
                accentColor: AppTheme.accentCyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TeacherStatsCard(
                icon: Icons.event_note_rounded,
                title: 'Classes Held',
                value: totalClasses.toString(),
                accentColor: AppTheme.accentCyanVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── Session Controls ───────────────────────────────────────
  Widget _buildSessionControls() {
    if (_currentSessionId == null) {
      return Column(
        children: [
          // Group Selector Dropdown
          _buildGroupDropdown(),
          const SizedBox(height: 14),
          // Start Session Button
          TeacherActionButtons(
            onPressed: _startClass,
            label: 'Create New Session',
            subtitle: 'Generate QR code for attendance',
            icon: Icons.qr_code_rounded,
          ),
        ],
      );
    } else {
      return _buildActiveSession();
    }
  }

  Widget _buildGroupDropdown() {
    if (currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('groups')
          .where('teacherUid', isEqualTo: currentUser!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.errorRed.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Error loading groups: ${snapshot.error}',
              style: GoogleFonts.outfit(
                  color: AppTheme.errorRed, fontSize: 13),
            ),
          );
        }
        if (!snapshot.hasData) return const SizedBox.shrink();
        if (snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline,
                    color: Colors.amber.shade700, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Create a class group in the Class Overview tab first.',
                    style: GoogleFonts.outfit(
                        color: Colors.amber.shade800, fontSize: 13),
                  ),
                ),
              ],
            ),
          );
        }

        if (_selectedGroupId == null ||
            !snapshot.data!.docs
                .any((d) => d.id == _selectedGroupId)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedGroupId = snapshot.data!.docs.first.id;
                _selectedGroupName = (snapshot.data!.docs.first.data()
                    as Map<String, dynamic>)['name'];
              });
            }
          });
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceSpace,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryGradientEnd),
            boxShadow: AppTheme.subtleShadow,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedGroupId,
              hint: Text('Select Class Group',
                  style: GoogleFonts.outfit()),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.accentCyan),
              items: snapshot.data!.docs.map((doc) {
                var data = doc.data() as Map<String, dynamic>;
                return DropdownMenuItem<String>(
                  value: doc.id,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school_rounded,
                            color: AppTheme.accentCyan, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Text(data['name'] ?? 'Unknown',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedGroupId = val;
                  _selectedGroupName = (snapshot.data!.docs
                          .firstWhere((d) => d.id == val)
                          .data()
                      as Map<String, dynamic>)['name'];
                });
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveSession() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSpace,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Column(
        children: [
          // Session Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppTheme.successGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Live — ${_selectedGroupName ?? ''}',
                        style: GoogleFonts.outfit(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Session #${_currentSessionId!.substring(_currentSessionId!.length - 6)}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.grey.shade900,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  // Export Button (Goldenrod)
                  Material(
                    color: AppTheme.accentCyanVariant,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _exportAttendance,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            const Icon(Icons.download_rounded,
                                color: AppTheme.accentCyan, size: 20),
                            const SizedBox(width: 6),
                            Text('Export', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.accentCyan, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // End Button
                  ElevatedButton.icon(
                    onPressed: _endClass,
                    icon: const Icon(Icons.stop_circle_rounded,
                        size: 18),
                    label: Text('End',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorRed,
                      foregroundColor: AppTheme.surfaceSpace,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          // QR Code
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSpace,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primaryGradientStart),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentCyan.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: QrImageView(
              data:
                  '$_currentSessionId|$_selectedGroupId|$_selectedGroupName',
              version: QrVersions.auto,
              size: 200.0,
              eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.circle,
                  color: AppTheme.textWhite),
              dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.circle,
                  color: AppTheme.textWhite),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ask students to scan this QR code',
            style: GoogleFonts.outfit(
                color: AppTheme.textSubtle, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─── Live Dashboard Section ─────────────────────────────────
  Widget _buildLiveDashboardSection() {
    return Container(
      height: 420,
      decoration: BoxDecoration(
        color: AppTheme.surfaceSpace,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.backgroundSpace,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24)),
              border: Border(
                  bottom: BorderSide(color: AppTheme.primaryGradientStart)),
            ),
            child: Row(
              children: [
                const Icon(Icons.monitor_heart_rounded,
                    color: AppTheme.accentCyan, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Live Monitor',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textWhite,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                if (_currentSessionId != null)
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('attendance')
                        .where('sessionId',
                            isEqualTo: _currentSessionId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      int count = snapshot.hasData
                          ? snapshot.data!.docs.length
                          : 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$count checked in',
                          style: GoogleFonts.outfit(
                            color: AppTheme.accentCyan,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          // Sort/Filter Bar (when session is active)
          if (_currentSessionId != null)
            SortFilterBar(
              currentSort: _sortOption,
              currentDirection: _sortDirection,
              onSortChanged: (option) =>
                  setState(() => _sortOption = option),
              onDirectionToggled: () => setState(() {
                _sortDirection =
                    _sortDirection == SortDirection.ascending
                        ? SortDirection.descending
                        : SortDirection.ascending;
              }),
            ),
          // Live Content
          Expanded(
            child: LiveSessionMonitor(
              currentSessionId: _currentSessionId,
              selectedGroupName: _selectedGroupName,
              onExport: _exportAttendance,
            ),
          ),
        ],
      ),
    );
  }
}
