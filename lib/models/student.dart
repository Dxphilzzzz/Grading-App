class Student {
  final String uid;

  /// The email address for login
  final String email;

  /// The student number the user typed in (e.g. "2023-00123").
  final String studentId;

  final String name;
  final String course;
  final String year;
  final String profileImageUrl;

  Student({
    this.uid = '',
    required this.email,
    required this.studentId,
    required this.name,
    required this.course,
    required this.year,
    this.profileImageUrl = '',
  });

  /// Compatibility getter for legacy widgets.
  String get id => studentId;

  // ── Firestore serialisation ─────────────────────────────────────────────
  factory Student.fromFirestore(Map<String, dynamic> data, String uid) {
    return Student(
      uid: uid,
      email: data['email'] ?? '',
      studentId: data['studentId'] ?? '',
      name: data['name'] ?? '',
      course: data['course'] ?? '',
      year: data['year'] ?? '',
      profileImageUrl: data['profileImageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'studentId': studentId,
      'name': name,
      'course': course,
      'year': year,
      'profileImageUrl': profileImageUrl,
    };
  }
}
