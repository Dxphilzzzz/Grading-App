import 'package:banzon_gradeapp/models/student.dart';

class ApiService {
  // Simulate network delay using Future.delayed
  static const Duration _delay = Duration(seconds: 2);

  // Default initial grades for demo purposes
  static final List<Map<String, dynamic>> _defaultGrades = [
    { "category": "Assessments", "item_name": "Assessment 1", "score": 85 },
    { "category": "Assessments", "item_name": "Assessment 2", "score": 88 },
    { "category": "Quizzes", "item_name": "Quiz 1", "score": 90 },
    { "category": "Quizzes", "item_name": "Quiz 2", "score": 95 },
    { "category": "Projects", "item_name": "Midterm Project", "score": 95 },
    { "category": "Oral", "item_name": "Recitation 1", "score": 88 },
    { "category": "Oral", "item_name": "Recitation 2", "score": 92 },
    { "category": "Exams", "item_name": "Midterm Exam", "score": 92 },
  ];

  static List<Map<String, dynamic>> _generateGradesForCourse(String courseName) {
    bool isTech = courseName.toLowerCase().contains("computer") || courseName.toLowerCase().contains("it");
    bool isMed = courseName.toLowerCase().contains("nursing") || courseName.toLowerCase().contains("med");
    
    String subject1 = isTech ? "Programming" : (isMed ? "Anatomy" : "General Science");
    String subject2 = isTech ? "Database" : (isMed ? "Physiology" : "Mathematics");

    final rand = [2, -1, 3, 5, -2, -4, 4];
    final baseScore = 85;

    return [
      { "category": "Assessments", "item_name": "$subject1 Assessment", "score": baseScore + rand[0] },
      { "category": "Assessments", "item_name": "$subject2 Assessment", "score": baseScore + rand[1] },
      { "category": "Quizzes", "item_name": "$subject1 Quiz", "score": baseScore + rand[2] },
      { "category": "Quizzes", "item_name": "$subject2 Quiz", "score": baseScore + rand[3] },
      { "category": "Projects", "item_name": "Midterm Project", "score": baseScore + rand[4] },
      { "category": "Oral", "item_name": "Recitation 1", "score": baseScore + rand[5] },
      { "category": "Oral", "item_name": "Recitation 2", "score": baseScore + rand[6] },
      { "category": "Exams", "item_name": "Midterm Exam", "score": baseScore + rand[0] },
    ];
  }

  // Mock database to store users and their unique grades
  static final Map<String, Map<String, dynamic>> _mockDatabase = {
    'test': {
      'password': 'password',
      'student': Student(
        email: 'test@example.com',
        studentId: 'test',
        name: "Test User",
        course: "B.S. Information Technology",
        year: "3rd Year",
      ),
      'grades': _defaultGrades
    },
  };

  Future<Student> login(String studentId, String password) async {
    await Future.delayed(_delay);
    
    if (studentId.isEmpty || password.isEmpty) {
      throw Exception("Student ID and Password are required");
    }

    if (_mockDatabase.containsKey(studentId)) {
      final userRecord = _mockDatabase[studentId]!;
      if (userRecord['password'] == password) {
        return userRecord['student'] as Student;
      } else {
        throw Exception("Invalid password");
      }
    } else {
      throw Exception("User not found. Please sign up or use 'test'/'password'");
    }
  }

  Future<Student> signup(Student student, String password) async {
    await Future.delayed(_delay);

    if (student.id.isEmpty || password.isEmpty || student.name.isEmpty) {
      throw Exception("All fields are required");
    }

    if (_mockDatabase.containsKey(student.id)) {
      throw Exception("Student ID already exists. Please sign in.");
    }

    _mockDatabase[student.id] = {
      'password': password,
      'student': student,
      'grades': _generateGradesForCourse(student.course), // Scope grades to the account
    };

    return student;
  }

  Future<Map<String, dynamic>> fetchGrades(String studentId) async {
    await Future.delayed(_delay);
    
    if (_mockDatabase.containsKey(studentId)) {
      final userRecord = _mockDatabase[studentId]!;
      final student = userRecord['student'] as Student;
      final userGrades = userRecord['grades'] as List<Map<String, dynamic>>;
      
      return {
        "student": student.name,
        "subject": "Main Major Subject (${student.course})",
        "grades": userGrades
      };
    } else {
      return {
        "student": "Unknown User",
        "subject": "Missing Subject",
        "grades": []
      };
    }
  }
}
