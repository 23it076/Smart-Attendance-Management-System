import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';
import '../models/user_model.dart';
import '../models/attendance_model.dart';
import 'package:intl/intl.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> with SingleTickerProviderStateMixin {
  final MockDataService _dataService = MockDataService();
  late TabController _tabController;
  
  List<AttendanceRecord> _records = [];
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _subjectStats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() async {
    setState(() => _isLoading = true);
    
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final user = _dataService.currentUser;
    if (user != null) {
      if (user.role == UserRole.student) {
        _records = _dataService.getStudentHistory(user.id);
        // Sort by date desc
        _records.sort((a, b) => b.date.compareTo(a.date));
        
        _stats = _dataService.getAttendanceStats(user.id);
        _subjectStats = _dataService.getSubjectWiseAttendance(user.id);
      } else {
        // Teacher View: Get Class Stats
        _subjectStats = _dataService.getClassStatsForTeacher(user.id);
        _stats = {}; // Not using summary stats for teacher yet
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _dataService.currentUser;
    final isTeacher = user?.role == UserRole.teacher;

    if (isTeacher) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Classes Analysis')),
        body: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : _buildTeacherAnalytics(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    if (_stats.isEmpty && _subjectStats.isEmpty) {
      return const Center(child: Text('No statistics available.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 24),
          const Text(
            'Subject-wise Attendance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._subjectStats.map((s) => _buildSubjectStatCard(s)).toList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final percentage = _stats['percentage'] ?? 0.0;
    final present = _stats['present'] ?? 0;
    final total = _stats['total'] ?? 0;
    
    Color color = Colors.green;
    if (percentage < 75) color = Colors.orange;
    if (percentage < 60) color = Colors.red;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Overall Attendance', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 10),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Present', '$present', Colors.green),
                _buildStatItem('Total Classes', '$total', Colors.blue),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildSubjectStatCard(Map<String, dynamic> stat) {
    final percentage = stat['percentage'] ?? 0.0;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(stat['subject'] ?? 'Unknown'),
        subtitle: Text(stat['code'] ?? ''),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: percentage >= 75 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: percentage >= 75 ? Colors.green : Colors.red,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_records.isEmpty) {
      return const Center(child: Text('No attendance records found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _records.length,
      itemBuilder: (context, index) {
        final record = _records[index];
        final dateStr = DateFormat('MMM dd, yyyy').format(record.date);
        final timeStr = DateFormat('hh:mm a').format(record.date);
        
        // Find subject name if possible
        String subject = 'Unknown Class';
        final cls = _dataService.getClassById(record.classId);
        if (cls != null) subject = cls.subject;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.green),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('$dateStr • $timeStr', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Present', style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildTeacherAnalytics() {
    if (_subjectStats.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.analytics_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'No Analytical Data Available',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create a class and enroll students to see attendance patterns here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/manage_classes').then((_) => _loadData()),
                child: const Text('Go to Manage Classes'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _subjectStats.length,
      itemBuilder: (context, index) {
        final stat = _subjectStats[index];
        final avgStr = (stat['avgAttendance'] as double).toStringAsFixed(1);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(stat['className'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                         color: Colors.blue.withOpacity(0.1),
                         borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${stat['studentCount']} Students', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(stat['subject'] ?? '', style: TextStyle(color: Colors.grey[600])),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Sessions', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text('${stat['totalSessions']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                     Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Avg Attendance', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text('$avgStr%', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: (stat['avgAttendance'] as double) > 75 ? Colors.green : Colors.orange)),
                      ],
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
