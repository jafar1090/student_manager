import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF2D5AF0); // Modern Royal Blue
  static const Color secondaryColor = Color(0xFF64748B); // Slate
  static const Color accentColor = Color(0xFF10B981); // Emerald
  static const Color errorColor = Color(0xFFEF4444); // Rose
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color cardColor = Colors.white;

  // Dark Mode Colors
  static const Color darkBackgroundColor = Color(0xFF0F172A);
  static const Color darkCardColor = Color(0xFF1E293B);

  // Spacing
  static const double paddingUnit = 8.0;
  static const double defaultPadding = 16.0;
  static const double borderRadius = 16.0;

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2D5AF0), Color(0xFF5D84FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Strings
  static const String appName = 'Student Manager';

  // Academic Levels
  static const List<String> schoolLevels = [
    'LKG', 'UKG',
    'Class 1', 'Class 2', 'Class 3', 'Class 4',
    'Class 5', 'Class 6', 'Class 7',
    'Class 8', 'Class 9', 'Class 10',
    'Plus One',
    'Plus Two',
    'Degree / College',
  ];

  // Streams (Conditional)
  static const List<String> hseStreams = [
    'Biology',
    'Computer Science',
    'Mathematics',
    'Commerce',
    'Humanities',
  ];

  static const List<String> degreeStreams = [
    'B.A.', 'B.Sc.', 'B.Com.', 'B.Tech', 'BCA', 'BBA', 'B.Ed.',
    'M.A.', 'M.Sc.', 'M.Com.', 'MBA', 'MCA', 'M.Tech',
  ];

  static const List<String> defaultDivisions = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'None',
  ];
}
