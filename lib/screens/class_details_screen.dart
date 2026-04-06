import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';
import '../models/class_model.dart';
import '../models/user_model.dart';

class ClassDetailsScreen extends StatefulWidget {
  final ClassModel classModel;
  
  const ClassDetailsScreen({Key? key, required this.classModel}) : super(key: key);

  @override
  State<ClassDetailsScreen> createState() => _ClassDetailsScreenState();
}

class _ClassDetailsScreenState extends State<ClassDetailsScreen> {
  final MockDataService _dataService = MockDataService();
  List<User> _enrolledStudents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEnrolledStudents();
  }

  void _loadEnrolledStudents() {
    setState(() => _isLoading = true);
    // Get all students enrolled in this class
    _enrolledStudents = _dataService.getUsersByIds(widget.classModel.studentIds);
    setState(() => _isLoading = false);
  }

  void _showAddStudentDialog() {
    final allStudents = _dataService.getAllStudents();
    final availableStudents = allStudents.where((s) => !widget.classModel.studentIds.contains(s.id)).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enroll Students'),
        content: availableStudents.isEmpty
            ? const Text('All students are already enrolled or no students found.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: availableStudents.length,
                  itemBuilder: (context, index) {
                    final student = availableStudents[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(student.name),
                      subtitle: Text(student.email),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.green),
                        onPressed: () async {
                          final success = await _dataService.enrollStudentInClass(widget.classModel.id, student.id);
                          if (success) {
                            Navigator.pop(context);
                            _loadEnrolledStudents();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${student.name} enrolled')),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _removeStudent(User student) async {
    final success = await _dataService.unenrollStudentFromClass(widget.classModel.id, student.id);
    if (success) {
      _loadEnrolledStudents();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${student.name} removed from class')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.classModel.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _showAddStudentDialog,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue.withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Subject: ${widget.classModel.subject}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Total Enrolled: ${_enrolledStudents.length} Students', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Enrolled Students', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _enrolledStudents.isEmpty
                    ? const Center(child: Text('No students enrolled in this class.'))
                    : ListView.builder(
                        itemCount: _enrolledStudents.length,
                        itemBuilder: (context, index) {
                          final student = _enrolledStudents[index];
                          return ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(student.name),
                            subtitle: Text(student.email),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                              onPressed: () => _removeStudent(student),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
