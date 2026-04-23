import 'package:hive_flutter/hive_flutter.dart';
import '../models/student_model.dart';

class HiveService {
  static const String _studentsBoxName = 'students';
  static Box<Student>? _studentsBox;

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(StudentAdapter());
    _studentsBox = await Hive.openBox<Student>(_studentsBoxName);
  }

  // Get students box
  static Box<Student> get studentsBox {
    if (_studentsBox == null || !_studentsBox!.isOpen) {
      throw Exception('Students box is not initialized');
    }
    return _studentsBox!;
  }

  // Add student
  Future<void> addStudent(Student student) async {
    await studentsBox.put(student.id, student);
  }

  // Update student
  Future<void> updateStudent(Student student) async {
    await studentsBox.put(student.id, student);
  }

  // Delete student
  Future<void> deleteStudent(String id) async {
    await studentsBox.delete(id);
  }

  // Get student by ID
  Student? getStudent(String id) {
    return studentsBox.get(id);
  }

  // Get all students
  List<Student> getAllStudents() {
    return studentsBox.values.toList();
  }

  // Search students
  List<Student> searchStudents(String query) {
    if (query.isEmpty) return getAllStudents();

    final lowerQuery = query.toLowerCase();
    return studentsBox.values.where((student) {
      return student.name.toLowerCase().contains(lowerQuery) ||
          student.studentId.toLowerCase().contains(lowerQuery) ||
          student.email.toLowerCase().contains(lowerQuery) ||
          student.course.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Filter students by age range
  List<Student> filterByAge(int minAge, int maxAge) {
    return studentsBox.values.where((student) {
      return student.age >= minAge && student.age <= maxAge;
    }).toList();
  }

  // Filter students by course
  List<Student> filterByCourse(String course) {
    return studentsBox.values.where((student) {
      return student.course.toLowerCase() == course.toLowerCase();
    }).toList();
  }

  // Filter students by blood group
  List<Student> filterByBloodGroup(String bloodGroup) {
    return studentsBox.values.where((student) {
      return student.bloodGroup.toLowerCase() == bloodGroup.toLowerCase();
    }).toList();
  }

  // Get all unique courses
  List<String> getAllCourses() {
    final courses = studentsBox.values.map((s) => s.course).toSet().toList();
    courses.sort();
    return courses;
  }

  // Get all unique blood groups
  List<String> getAllBloodGroups() {
    final bloodGroups =
        studentsBox.values.map((s) => s.bloodGroup).toSet().toList();
    bloodGroups.sort();
    return bloodGroups;
  }

  // Clear all students (for testing)
  Future<void> clearAll() async {
    await studentsBox.clear();
  }

  // Close box
  Future<void> close() async {
    await studentsBox.close();
  }
}
