import 'package:flutter_test/flutter_test.dart';
import 'package:banzon_gradeapp/models/grade.dart';

void main() {
  group('Grade Model Logic Tests', () {
    test('should construct a Grade and access properties', () {
      final grade = Grade(
        category: 'Quizzes',
        itemName: 'Quiz 1',
        score: 95,
      );

      expect(grade.category, 'Quizzes');
      expect(grade.itemName, 'Quiz 1');
      expect(grade.score, 95);
    });

    test('should map numeric scores to correct status values', () {
      expect(Grade(category: 'Q', itemName: 'Q1', score: 95).status, 'Excellent');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 90).status, 'Excellent');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 85).status, 'Good');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 80).status, 'Good');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 75).status, 'Passing');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 70).status, 'Passing');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 65).status, 'Needs Improvement');
      expect(Grade(category: 'Q', itemName: 'Q1', score: 0).status, 'Needs Improvement');
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'category': 'Exams',
        'item_name': 'Midterm',
        'score': 88,
      };

      final grade = Grade.fromJson(json);

      expect(grade.category, 'Exams');
      expect(grade.itemName, 'Midterm');
      expect(grade.score, 88);
    });

    test('should serialize to JSON correctly', () {
      final grade = Grade(
        category: 'Assignments',
        itemName: 'Homework 1',
        score: 72,
      );

      final json = grade.toJson();

      expect(json['category'], 'Assignments');
      expect(json['item_name'], 'Homework 1');
      expect(json['score'], 72);
    });
  });
}
