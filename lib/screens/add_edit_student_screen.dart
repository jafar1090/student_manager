import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import '../utils/app_constants.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;

  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _studentIdController;
  late TextEditingController _emailController;
  late TextEditingController _courseController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  String _selectedBloodGroup = 'A+';
  late String _selectedLevel;
  String? _selectedStream;
  late String _selectedDivision;
  String? _profilePath;
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _levels = AppConstants.schoolLevels;
  final List<String> _divisions = AppConstants.defaultDivisions;
  final ImagePicker _picker = ImagePicker();

  bool get isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _ageController = TextEditingController(text: widget.student?.age.toString() ?? '');
    _studentIdController = TextEditingController(text: widget.student?.studentId ?? '');
    _emailController = TextEditingController(text: widget.student?.email ?? '');
    _courseController = TextEditingController(text: widget.student?.course ?? '');
    _phoneController = TextEditingController(text: widget.student?.phoneNumber ?? '');
    _addressController = TextEditingController(text: widget.student?.address ?? '');
    _selectedBloodGroup = widget.student?.bloodGroup ?? 'A+';
    
    // Parse existing course to extract Level and Stream if possible
    final existingCourse = widget.student?.course ?? _levels.first;
    if (existingCourse.contains(' - ')) {
      final parts = existingCourse.split(' - ');
      _selectedLevel = parts[0];
      _selectedStream = parts[1];
    } else {
      _selectedLevel = _levels.contains(existingCourse) ? existingCourse : _levels.first;
      _selectedStream = null;
    }
    
    // Handle legacy conversion from '-' to 'None'
    _selectedDivision = widget.student?.division ?? 'None';
    if (_selectedDivision == '-') _selectedDivision = 'None';
    _profilePath = widget.student?.profilePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    _courseController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Profile' : 'New Enrollment'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePicker(),
              const SizedBox(height: 32),
              _buildSectionHeader('Basic Information'),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_rounded,
                validator: (v) => v!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTextField(
                      controller: _studentIdController,
                      label: 'Student ID',
                      icon: Icons.badge_rounded,
                      validator: (v) => v!.isEmpty ? 'Enter ID' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: _buildTextField(
                      controller: _ageController,
                      label: 'Age',
                      icon: Icons.cake_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Contact Details'),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => !v!.contains('@') ? 'Invalid email' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Enter phone' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _addressController,
                label: 'Address',
                icon: Icons.home_rounded,
                maxLines: 2,
                validator: (v) => v!.isEmpty ? 'Enter address' : null,
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Academic & Medical'),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _selectedLevel,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Level / Class',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      ),
                      items: _levels.map((l) => DropdownMenuItem(value: l, child: Text(l, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _selectedLevel = v!;
                          _selectedStream = null; // Reset stream when level changes
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: _selectedDivision,
                      decoration: const InputDecoration(
                        labelText: 'Division',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      ),
                      items: _divisions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) => setState(() => _selectedDivision = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Conditional Stream Dropdown
              if (_showStreamDropdown())
              FadeInDown(
                duration: const Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: DropdownButtonFormField<String>(
                    value: _selectedStream,
                    decoration: const InputDecoration(
                      labelText: 'Select Stream / Subject',
                      prefixIcon: Icon(Icons.category_rounded, size: 20),
                    ),
                    items: _getStreamList().map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedStream = v),
                    validator: (v) => v == null ? 'Select a stream' : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildDropdownField(),
              const SizedBox(height: 48),
              _buildSaveButton(context),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: AppConstants.secondaryColor,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
      validator: validator,
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppConstants.secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppConstants.primaryColor.withOpacity(0.2), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: _profilePath != null
                  ? Image.file(File(_profilePath!), fit: BoxFit.cover)
                  : Icon(Icons.person_rounded, size: 60, color: AppConstants.primaryColor.withOpacity(0.5)),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(Icons.camera_alt_rounded, size: 20, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        // Save image to app directory for persistence
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = path.basename(image.path);
        final savedImage = await File(image.path).copy('${appDir.path}/$fileName');
        
        setState(() {
          _profilePath = savedImage.path;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  bool _showStreamDropdown() {
    return _selectedLevel.contains('Plus') || _selectedLevel.contains('Degree');
  }

  List<String> _getStreamList() {
    if (_selectedLevel.contains('Plus')) {
      return AppConstants.hseStreams;
    } else if (_selectedLevel.contains('Degree')) {
      return AppConstants.degreeStreams;
    }
    return [];
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: _selectedBloodGroup,
      decoration: const InputDecoration(
        labelText: 'Blood Group',
        prefixIcon: Icon(Icons.bloodtype_rounded, size: 20),
      ),
      items: _bloodGroups.map((bg) => DropdownMenuItem(value: bg, child: Text(bg))).toList(),
      onChanged: (v) => setState(() => _selectedBloodGroup = v!),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: AppConstants.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: _saveStudent,
        child: Text(
          isEditing ? 'Update Record' : 'Enroll Student',
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _saveStudent() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<StudentProvider>(context, listen: false);
      final now = DateTime.now();

      final student = Student(
        id: widget.student?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        studentId: _studentIdController.text.trim(),
        email: _emailController.text.trim(),
        course: _selectedStream != null ? '$_selectedLevel - $_selectedStream' : _selectedLevel,
        division: _selectedDivision,
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        bloodGroup: _selectedBloodGroup,
        profilePath: _profilePath,
        createdAt: widget.student?.createdAt ?? now,
        updatedAt: now,
      );

      try {
        if (isEditing) {
          await provider.updateStudent(student);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Student profile updated successfully'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          await provider.addStudent(student);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('New student enrolled successfully'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green,
              ),
            );
          }
        }
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppConstants.errorColor),
          );
        }
      }
    }
  }
}
