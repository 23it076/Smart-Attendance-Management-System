import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';
import '../models/class_model.dart';
import '../models/user_model.dart';

class ManageClassesScreen extends StatefulWidget {
  const ManageClassesScreen({Key? key}) : super(key: key);

  @override
  State<ManageClassesScreen> createState() => _ManageClassesScreenState();
}

class _ManageClassesScreenState extends State<ManageClassesScreen> {
  final MockDataService _dataService = MockDataService();
  final TextEditingController _classNameController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  List<ClassModel> _classes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  void _loadClasses() {
    setState(() {
      _isLoading = true;
    });
    // In a real app this would be async.
    final user = _dataService.currentUser;
    if (user != null) {
      _classes = _dataService.getClassesForTeacher(user.id);
    }
    setState(() {
      _isLoading = false;
    });
  }

  void _addClass() async {
    final name = _classNameController.text.trim();
    final subject = _subjectController.text.trim();
    final user = _dataService.currentUser;

    if (name.isEmpty || subject.isEmpty || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    Navigator.pop(context); // Close dialog

    await _dataService.createClass(name, subject, user.id);
    
    _classNameController.clear();
    _subjectController.clear();
    _loadClasses(); // Refresh list

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Class created successfully')),
    );
  }

  void _showAddClassDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Class'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _classNameController,
              decoration: const InputDecoration(labelText: 'Class Name (e.g., 10th Grade A)'),
            ),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject (e.g., Mathematics)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _addClass,
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Classes')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddClassDialog,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? const Center(child: Text('No classes found. Tap + to add one.'))
              : ListView.builder(
                  itemCount: _classes.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final cls = _classes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Text(cls.subject.substring(0, 1).toUpperCase(), 
                            style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(cls.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(cls.subject),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pushNamed(
                            context, 
                            '/class_details',
                            arguments: cls,
                          ).then((_) => _loadClasses()); // Reload when coming back
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
