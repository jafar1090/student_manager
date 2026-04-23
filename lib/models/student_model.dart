import 'package:hive/hive.dart';

part 'student_model.g.dart';

@HiveType(typeId: 0)
class Student extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int age;

  @HiveField(3)
  String studentId;

  @HiveField(4)
  String email;

  @HiveField(5)
  String course;

  @HiveField(6)
  String phoneNumber;

  @HiveField(7)
  String address;

  @HiveField(8)
  String bloodGroup;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  @HiveField(11)
  String? division;

  @HiveField(12)
  String? profilePath;

  Student({
    required this.id,
    required this.name,
    required this.age,
    required this.studentId,
    required this.email,
    required this.course,
    this.division,
    this.profilePath,
    required this.phoneNumber,
    required this.address,
    required this.bloodGroup,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to JSON for Firebase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'studentId': studentId,
      'email': email,
      'course': course,
      'division': division,
      'profilePath': profilePath,
      'phoneNumber': phoneNumber,
      'address': address,
      'bloodGroup': bloodGroup,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from JSON (Firebase)
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as int,
      studentId: json['studentId'] as String,
      email: json['email'] as String,
      course: json['course'] as String,
      division: json['division'] as String? ?? 'None',
      profilePath: json['profilePath'] as String?,
      phoneNumber: json['phoneNumber'] as String,
      address: json['address'] as String,
      bloodGroup: json['bloodGroup'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // Copy with method for updates
  Student copyWith({
    String? id,
    String? name,
    int? age,
    String? studentId,
    String? email,
    String? course,
    String? division,
    String? profilePath,
    String? phoneNumber,
    String? address,
    String? bloodGroup,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      course: course ?? this.course,
      division: division ?? this.division,
      profilePath: profilePath ?? this.profilePath,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Student(id: $id, name: $name, studentId: $studentId, course: $course, division: $division)';
  }
}
