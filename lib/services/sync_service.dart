import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/student_model.dart';
import 'hive_service.dart';
import 'firebase_service.dart';

enum SyncStatus { synced, syncing, offline, error }

class SyncService {
  final HiveService _hiveService = HiveService();
  final FirebaseService _firebaseService = FirebaseService();
  final Connectivity _connectivity = Connectivity();

  SyncStatus _status = SyncStatus.offline;
  SyncStatus get status => _status;

  // Check internet connectivity
  Future<bool> hasInternet() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Sync all local data to Firebase
  Future<void> syncToFirebase() async {
    if (!await hasInternet()) {
      _status = SyncStatus.offline;
      return;
    }

    try {
      _status = SyncStatus.syncing;
      final localStudents = _hiveService.getAllStudents();

      // Batch upload all students
      if (localStudents.isNotEmpty) {
        await _firebaseService.batchUpload(localStudents);
      }

      _status = SyncStatus.synced;
    } catch (e) {
      print('Error syncing to Firebase: $e');
      _status = SyncStatus.error;
    }
  }

  // Sync from Firebase to local
  Future<void> syncFromFirebase() async {
    if (!await hasInternet()) {
      _status = SyncStatus.offline;
      return;
    }

    try {
      _status = SyncStatus.syncing;
      final firebaseStudents = await _firebaseService.getAllStudents();

      // Update local database with Firebase data
      for (var student in firebaseStudents) {
        await _hiveService.addStudent(student);
      }

      _status = SyncStatus.synced;
    } catch (e) {
      print('Error syncing from Firebase: $e');
      _status = SyncStatus.error;
    }
  }

  // Full bidirectional sync (merge strategy: last-write-wins)
  Future<void> fullSync() async {
    if (!await hasInternet()) {
      _status = SyncStatus.offline;
      return;
    }

    try {
      _status = SyncStatus.syncing;

      final localStudents = _hiveService.getAllStudents();
      final firebaseStudents = await _firebaseService.getAllStudents();

      // Create maps for easier comparison
      final localMap = {for (var s in localStudents) s.id: s};
      final firebaseMap = {for (var s in firebaseStudents) s.id: s};

      // Merge: last-write-wins strategy
      final allIds = {...localMap.keys, ...firebaseMap.keys};

      for (var id in allIds) {
        final localStudent = localMap[id];
        final firebaseStudent = firebaseMap[id];

        if (localStudent == null && firebaseStudent != null) {
          // Only in Firebase, add to local
          await _hiveService.addStudent(firebaseStudent);
        } else if (localStudent != null && firebaseStudent == null) {
          // Only in local, add to Firebase
          await _firebaseService.addStudent(localStudent);
        } else if (localStudent != null && firebaseStudent != null) {
          // In both, use the most recent one
          if (localStudent.updatedAt.isAfter(firebaseStudent.updatedAt)) {
            await _firebaseService.updateStudent(localStudent);
          } else if (firebaseStudent.updatedAt
              .isAfter(localStudent.updatedAt)) {
            await _hiveService.updateStudent(firebaseStudent);
          }
        }
      }

      _status = SyncStatus.synced;
    } catch (e) {
      print('Error during full sync: $e');
      _status = SyncStatus.error;
    }
  }

  // Add student with sync
  Future<void> addStudentWithSync(Student student) async {
    await _hiveService.addStudent(student);

    if (await hasInternet()) {
      try {
        await _firebaseService.addStudent(student);
        _status = SyncStatus.synced;
      } catch (e) {
        print('Error syncing new student to Firebase: $e');
        _status = SyncStatus.error;
      }
    } else {
      _status = SyncStatus.offline;
    }
  }

  // Update student with sync
  Future<void> updateStudentWithSync(Student student) async {
    await _hiveService.updateStudent(student);

    if (await hasInternet()) {
      try {
        await _firebaseService.updateStudent(student);
        _status = SyncStatus.synced;
      } catch (e) {
        print('Error syncing updated student to Firebase: $e');
        _status = SyncStatus.error;
      }
    } else {
      _status = SyncStatus.offline;
    }
  }

  // Delete student with sync
  Future<void> deleteStudentWithSync(String id) async {
    await _hiveService.deleteStudent(id);

    if (await hasInternet()) {
      try {
        await _firebaseService.deleteStudent(id);
        _status = SyncStatus.synced;
      } catch (e) {
        print('Error syncing deleted student to Firebase: $e');
        _status = SyncStatus.error;
      }
    } else {
      _status = SyncStatus.offline;
    }
  }

  // Listen to connectivity changes
  Stream<SyncStatus> get statusStream {
    return _connectivity.onConnectivityChanged.asyncMap((result) async {
      if (result == ConnectivityResult.none) {
        _status = SyncStatus.offline;
      } else {
        await fullSync();
      }
      return _status;
    });
  }
}
