import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../services/sync_service.dart';
import '../widgets/student_card.dart';
import '../utils/app_constants.dart';
import 'add_edit_student_screen.dart';
import 'student_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<StudentProvider>(context, listen: false);
    _searchController.text = provider.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<StudentProvider>(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          _buildSyncIndicator(provider.syncStatus),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortMenu(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Header Stats
          SliverToBoxAdapter(
            child: _buildHeaderStats(provider),
          ),

          // Search & Filter Bar
          SliverToBoxAdapter(
            child: _buildSearchBar(context, provider),
          ),

          // Students List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: provider.students.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final student = provider.students[index];
                        return StudentCard(
                          student: student,
                          onTap: () => _navigateToDetail(context, student),
                          onDelete: () => _confirmDelete(context, student.id),
                        );
                      },
                      childCount: provider.students.length,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddEdit(context, null),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Student', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeaderStats(StudentProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          _buildStatCard(
            'Total Students',
            provider.totalStudents.toString(),
            Icons.people_alt_rounded,
            AppConstants.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppConstants.secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, StudentProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, ID...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          provider.searchStudents('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) => provider.searchStudents(value),
            ),
          ),
          const SizedBox(width: 12),
          _buildFilterButton(provider),
        ],
      ),
    );
  }

  Widget _buildFilterButton(StudentProvider provider) {
    final hasActiveFilter = provider.students.length != provider.totalStudents;
    return Container(
      decoration: BoxDecoration(
        color: hasActiveFilter ? AppConstants.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasActiveFilter ? AppConstants.primaryColor : Colors.grey.shade300,
        ),
      ),
      child: IconButton(
        icon: Icon(
          Icons.filter_list_rounded,
          color: hasActiveFilter ? Colors.white : AppConstants.secondaryColor,
        ),
        onPressed: () => _showFilterDialog(context),
      ),
    );
  }

  Widget _buildSyncIndicator(SyncStatus status) {
    Color color;
    IconData icon;

    switch (status) {
      case SyncStatus.synced:
        color = AppConstants.accentColor;
        icon = Icons.cloud_done_rounded;
        break;
      case SyncStatus.syncing:
        color = Colors.orange;
        icon = Icons.sync_rounded;
        break;
      default:
        color = Colors.grey;
        icon = Icons.cloud_off_rounded;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.school_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No students found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _showSortMenu(BuildContext context) {
    final provider = Provider.of<StudentProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sort By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSortOption('Name (A-Z)', 'name_asc', provider),
            _buildSortOption('Name (Z-A)', 'name_desc', provider),
            _buildSortOption('Newest First', 'date_newest', provider),
            _buildSortOption('Age (Low-High)', 'age_asc', provider),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String value, StudentProvider provider) {
    return ListTile(
      title: Text(label),
      leading: const Icon(Icons.sort_rounded),
      onTap: () {
        provider.setSortBy(value);
        Navigator.pop(context);
      },
    );
  }

  void _showFilterDialog(BuildContext context) {
    final provider = Provider.of<StudentProvider>(context, listen: false);
    final courses = provider.getAllCourses();
    final bloodGroups = provider.getAllBloodGroups();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text(
                  'Quick Filter',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    provider.clearFilters();
                    Navigator.pop(context);
                  },
                  child: const Text('Reset All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildFilterLabel('By Course'),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildChoiceChip(
                    label: 'All',
                    selected: provider.students.length == provider.totalStudents,
                    onSelected: (s) => provider.filterByCourse(''),
                  ),
                  ...courses.map((c) => _buildChoiceChip(
                        label: c,
                        selected: provider.students.isNotEmpty && provider.students.every((s) => s.course == c),
                        onSelected: (s) => provider.filterByCourse(c),
                      )),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            _buildFilterLabel('By Blood Group'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: bloodGroups.map((bg) => _buildChoiceChip(
                label: bg,
                selected: provider.students.isNotEmpty && provider.students.any((s) => s.bloodGroup == bg) && provider.students.length < provider.totalStudents, // Simple check
                onSelected: (s) => provider.filterByBloodGroup(s ? bg : ''),
              )).toList(),
            ),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('See Results', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppConstants.secondaryColor,
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required Function(bool) onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        backgroundColor: Colors.transparent,
        selectedColor: AppConstants.primaryColor.withOpacity(0.1),
        checkmarkColor: AppConstants.primaryColor,
        labelStyle: TextStyle(
          color: selected ? AppConstants.primaryColor : AppConstants.secondaryColor,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? AppConstants.primaryColor : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, dynamic student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentDetailScreen(student: student),
      ),
    );
  }

  void _navigateToAddEdit(BuildContext context, dynamic student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditStudentScreen(student: student),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Student?'),
        content: const Text('Are you sure you want to remove this student record? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppConstants.secondaryColor)),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<StudentProvider>(context, listen: false).deleteStudent(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Student record deleted'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  action: SnackBarAction(
                    label: 'Close',
                    onPressed: () {},
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
