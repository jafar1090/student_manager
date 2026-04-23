import 'package:flutter/foundation.dart';
import '../models/student_model.dart';
import '../services/hive_service.dart';
import '../services/sync_service.dart';
import '../services/preferences_service.dart';

class StudentProvider with ChangeNotifier {
  final HiveService _hiveService = HiveService();
  final SyncService _syncService = SyncService();

  List<Student> _students = [];
  List<Student> _filteredStudents = [];
  String _searchQuery = '';
  String _sortBy = 'name_asc';
  String _filterCourse = '';
  String _filterBloodGroup = '';
  int? _filterMinAge;
  int? _filterMaxAge;

  // Getters
  List<Student> get students => _filteredStudents;
  String get searchQuery => _searchQuery;
  SyncStatus get syncStatus => _syncService.status;
  int get totalStudents => _students.length;

  // Stats Getters
  Map<String, int> get courseDistribution {
    final Map<String, int> dist = {};
    for (var s in _students) {
      dist[s.course] = (dist[s.course] ?? 0) + 1;
    }
    return dist;
  }

  Map<String, int> get bloodGroupDistribution {
    final Map<String, int> dist = {};
    for (var s in _students) {
      dist[s.bloodGroup] = (dist[s.bloodGroup] ?? 0) + 1;
    }
    return dist;
  }

  double get averageAge {
    if (_students.isEmpty) return 0;
    final totalAge = _students.fold(0, (sum, s) => sum + s.age);
    return totalAge / _students.length;
  }

  // Initialize provider
  Future<void> initialize() async {
    await loadStudents(); // Load from Hive first for instant UI
    _loadPreferences();
    _applyFiltersAndSort();
    notifyListeners();

    // Always trigger a background sync with Firebase on launch
    syncNow();

    // Listen to sync status changes
    _syncService.statusStream.listen((_) {
      loadStudents();
    });
  }

  // Load all students from Hive
  Future<void> loadStudents() async {
    _students = _hiveService.getAllStudents();
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Load saved preferences
  void _loadPreferences() {
    _searchQuery = PreferencesService.getLastSearchQuery();
    _sortBy = PreferencesService.getSortPreference();
    _filterCourse = PreferencesService.getFilterCourse();
    _filterBloodGroup = PreferencesService.getFilterBloodGroup();
  }

  // Add student
  Future<void> addStudent(Student student) async {
    await _syncService.addStudentWithSync(student);
    await loadStudents();
  }

  // Update student
  Future<void> updateStudent(Student student) async {
    final updatedStudent = student.copyWith(updatedAt: DateTime.now());
    await _syncService.updateStudentWithSync(updatedStudent);
    await loadStudents();
  }

  // Delete student
  Future<void> deleteStudent(String id) async {
    await _syncService.deleteStudentWithSync(id);
    await loadStudents();
  }

  // Search students
  void searchStudents(String query) {
    _searchQuery = query;
    PreferencesService.setLastSearchQuery(query);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Set sort preference
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    PreferencesService.setSortPreference(sortBy);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by course
  void filterByCourse(String course) {
    _filterCourse = course;
    PreferencesService.setFilterCourse(course);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by blood group
  void filterByBloodGroup(String bloodGroup) {
    _filterBloodGroup = bloodGroup;
    PreferencesService.setFilterBloodGroup(bloodGroup);
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by age range
  void filterByAgeRange(int? minAge, int? maxAge) {
    _filterMinAge = minAge;
    _filterMaxAge = maxAge;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _filterCourse = '';
    _filterBloodGroup = '';
    _filterMinAge = null;
    _filterMaxAge = null;
    PreferencesService.setLastSearchQuery('');
    PreferencesService.setFilterCourse('');
    PreferencesService.setFilterBloodGroup('');
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Apply filters and sorting
  void _applyFiltersAndSort() {
    List<Student> result = List.from(_students);

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((student) {
        return student.name.toLowerCase().contains(query) ||
            student.studentId.toLowerCase().contains(query) ||
            student.email.toLowerCase().contains(query) ||
            student.course.toLowerCase().contains(query);
      }).toList();
    }

    // Apply course filter
    if (_filterCourse.isNotEmpty) {
      result = result.where((s) => s.course == _filterCourse).toList();
    }

    // Apply blood group filter
    if (_filterBloodGroup.isNotEmpty) {
      result = result.where((s) => s.bloodGroup == _filterBloodGroup).toList();
    }

    // Apply age range filter
    if (_filterMinAge != null && _filterMaxAge != null) {
      result = result.where((s) {
        return s.age >= _filterMinAge! && s.age <= _filterMaxAge!;
      }).toList();
    }

    // Apply sorting
    switch (_sortBy) {
      case 'name_asc':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        result.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'age_asc':
        result.sort((a, b) => a.age.compareTo(b.age));
        break;
      case 'age_desc':
        result.sort((a, b) => b.age.compareTo(a.age));
        break;
      case 'date_newest':
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'date_oldest':
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }

    _filteredStudents = result;
  }

  // Get all unique courses
  List<String> getAllCourses() {
    return _hiveService.getAllCourses();
  }

  // Get all unique blood groups
  List<String> getAllBloodGroups() {
    return _hiveService.getAllBloodGroups();
  }

  // Manual sync
  Future<void> syncNow() async {
    await _syncService.fullSync();
    await loadStudents();
  }

  // Refresh (reload and sync)
  Future<void> refresh() async {
    await syncNow();
  }
}
