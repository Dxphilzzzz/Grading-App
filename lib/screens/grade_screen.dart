import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:banzon_gradeapp/providers/auth_provider.dart';
import 'package:banzon_gradeapp/providers/grade_provider.dart';
import 'package:banzon_gradeapp/models/grade.dart';
import 'package:banzon_gradeapp/core/constants/app_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GradeScreen extends StatefulWidget {
  const GradeScreen({super.key});

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchGrades());
  }

  Future<void> _fetchGrades() async {
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    if (authProv.currentStudent != null) {
      await Provider.of<GradeProvider>(context, listen: false)
          .fetchGrades(authProv.currentStudent!.id);
    }
  }

  Map<String, List<Grade>> _groupGradesByCategory(List<Grade> grades) {
    final Map<String, List<Grade>> grouped = {};
    for (var g in grades) {
      if (!grouped.containsKey(g.category)) {
        grouped[g.category] = [];
      }
      grouped[g.category]!.add(g);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Academic Performance'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Consumer<GradeProvider>(
        builder: (context, gradeProv, _) {
          if (gradeProv.isLoading && gradeProv.grades.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (gradeProv.errorMessage != null && gradeProv.grades.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    gradeProv.errorMessage!,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _fetchGrades,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ).animate().fadeIn();
          }

          if (gradeProv.grades.isEmpty) {
            return const Center(
              child: Text("No grading records found."),
            );
          }

          final groupedGrades = _groupGradesByCategory(gradeProv.grades);

          return RefreshIndicator(
            onRefresh: _fetchGrades,
            color: AppColors.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSubjectHeader(gradeProv.subjectName),
                  const SizedBox(height: 24),
                  ...groupedGrades.entries.map((entry) {
                    return _buildCategorySection(entry.key, entry.value);
                  }),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubjectHeader(String subjectName) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT SUBJECT',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subjectName.isNotEmpty ? subjectName : 'No Subject Selected',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2, end: 0);
  }

  Widget _buildCategorySection(String categoryName, List<Grade> grades) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Text(
            categoryName.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.textDisabled.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildTableHeader(),
              const Divider(height: 1, color: Colors.black12),
              ...grades.asMap().entries.map((entry) {
                return _buildGradeRow(entry.value, entry.key == grades.length - 1);
              }),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: const Row(
        children: [
          Expanded(flex: 3, child: Text('ACTIVITY', style: _headerStyle)),
          Expanded(flex: 2, child: Text('SCORE', style: _headerStyle, textAlign: TextAlign.right)),
          Expanded(flex: 2, child: Text('STATUS', style: _headerStyle, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildGradeRow(Grade grade, bool isLast) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  grade.itemName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  grade.score.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getGradeColor(grade.score).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _getGradeColor(grade.score).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      grade.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _getGradeColor(grade.score),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, indent: 20, endIndent: 20, color: AppColors.textDisabled.withOpacity(0.1)),
      ],
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: AppColors.textDisabled,
    letterSpacing: 0.5,
  );

  Color _getGradeColor(int score) {
    if (score >= 90) return AppColors.gradeExcellent;
    if (score >= 80) return AppColors.gradeGood;
    if (score >= 70) return AppColors.gradeNeedsImprovement;
    return AppColors.gradePoor;
  }
}

