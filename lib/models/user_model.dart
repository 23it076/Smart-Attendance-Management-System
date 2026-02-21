
enum UserRole { teacher, student }

class User {
  final String id;
  final String name;
  final String email;
  final String password; // In a real app, this should be hashed!
  final UserRole role;
  final String department;
  final String phone;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.department = '',
    this.phone = '',
  });
}
