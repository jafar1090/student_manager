import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../utils/app_constants.dart';
import 'add_edit_student_screen.dart';

class StudentDetailScreen extends StatelessWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // Elegant Header with Backdrop
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (student.profilePath != null) ...[
                    Image.file(File(student.profilePath!), fit: BoxFit.cover),
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(color: Colors.black.withOpacity(0.3)),
                    ),
                  ] else
                    Container(
                      decoration: const BoxDecoration(
                        gradient: AppConstants.primaryGradient,
                      ),
                    ),
                  _buildHeaderContent(student, isDark),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () => _navigateToEdit(context),
              ),
            ],
            iconTheme: const IconThemeData(color: Colors.white),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, 'Personal Details'),
                  _buildInfoCard(context, [
                    _DetailRow(Icons.badge_rounded, 'Student ID', student.studentId),
                    _DetailRow(Icons.cake_rounded, 'Age', '${student.age} years'),
                    _DetailRow(Icons.bloodtype_rounded, 'Blood Group', student.bloodGroup, color: AppConstants.errorColor),
                  ]),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Contact Information'),
                  _buildInfoCard(context, [
                    _DetailRow(Icons.email_rounded, 'Email Address', student.email),
                    _DetailRow(Icons.phone_rounded, 'Phone Number', student.phoneNumber),
                    _DetailRow(Icons.home_rounded, 'Home Address', student.address),
                  ]),

                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Academic Info'),
                  _buildInfoCard(context, [
                    _DetailRow(Icons.school_rounded, 'Course / Class', student.course),
                    _DetailRow(Icons.group_work_rounded, 'Division', student.division ?? '-'),
                    _DetailRow(Icons.calendar_today_rounded, 'Date Joined', _formatDate(student.createdAt)),
                  ]),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderContent(Student student, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 48),
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipOval(
            child: student.profilePath != null
                ? Image.file(File(student.profilePath!), fit: BoxFit.cover)
                : Center(
                    child: Text(
                      student.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          student.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            student.course,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, List<_DetailRow> rows) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
        ),
      ),
      child: Column(
        children: rows.map((row) {
          final isLast = rows.indexOf(row) == rows.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (row.color ?? AppConstants.primaryColor).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(row.icon, size: 20, color: row.color ?? AppConstants.primaryColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.label,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : AppConstants.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            row.value,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast) const Divider(height: 16, thickness: 0.5),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _navigateToEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditStudentScreen(student: student),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _DetailRow {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  _DetailRow(this.icon, this.label, this.value, {this.color});
}
