
class ClassModel {
  final String id;
  final String name; // e.g., "10th Grade A"
  final String subject; // e.g., "Mathematics"
  final String teacherId;
  final List<String> studentIds; // IDs of students enrolled in this class

  ClassModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.teacherId,
    required this.studentIds,
  });
}
