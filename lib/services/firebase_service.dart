import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class FirebaseService {
  static const String _studentsCollection = 'students';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get students collection reference
  CollectionReference get _studentsRef =>
      _firestore.collection(_studentsCollection);

  // Add student to Firestore
  Future<void> addStudent(Student student) async {
    try {
      await _studentsRef.doc(student.id).set(student.toJson());
    } catch (e) {
      print('Error adding student to Firebase: $e');
      rethrow;
    }
  }

  // Update student in Firestore
  Future<void> updateStudent(Student student) async {
    try {
      await _studentsRef.doc(student.id).update(student.toJson());
    } catch (e) {
      print('Error updating student in Firebase: $e');
      rethrow;
    }
  }

  // Delete student from Firestore
  Future<void> deleteStudent(String id) async {
    try {
      await _studentsRef.doc(id).delete();
    } catch (e) {
      print('Error deleting student from Firebase: $e');
      rethrow;
    }
  }

  // Get student by ID
  Future<Student?> getStudent(String id) async {
    try {
      final doc = await _studentsRef.doc(id).get();
      if (doc.exists) {
        return Student.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting student from Firebase: $e');
      return null;
    }
  }

  // Get all students
  Future<List<Student>> getAllStudents() async {
    try {
      final snapshot = await _studentsRef.get();
      return snapshot.docs
          .map((doc) => Student.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting all students from Firebase: $e');
      return [];
    }
  }

  // Listen to real-time updates
  Stream<List<Student>> studentsStream() {
    return _studentsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Student.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Batch upload (for initial sync)
  Future<void> batchUpload(List<Student> students) async {
    try {
      final batch = _firestore.batch();
      for (var student in students) {
        batch.set(_studentsRef.doc(student.id), student.toJson());
      }
      await batch.commit();
    } catch (e) {
      print('Error batch uploading students: $e');
      rethrow;
    }
  }

  // Check if Firestore is available
  Future<bool> isAvailable() async {
    try {
      await _firestore.collection('_health_check').limit(1).get();
      return true;
    } catch (e) {
      return false;
    }
  }
}
