import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:banzon_gradeapp/models/student.dart';

/// Wraps Firebase Auth + Firestore operations for user management.
class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Auth state ───────────────────────────────────────────────────────────

  /// Stream that emits whenever the sign-in state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently signed-in Firebase user, or null.
  User? get currentUser => _auth.currentUser;

  // ── Sign-in / Sign-up ────────────────────────────────────────────────────

  /// Authenticates an existing user using their email.
  Future<Student> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required.');
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return _fetchStudentProfile(credential.user!.uid);
  }

  /// Creates a new Firebase Auth account and writes the student profile to
  /// Firestore under `users/{uid}`.
  Future<Student> signup(Student student, String password) async {
    if (student.studentId.isEmpty || password.isEmpty || student.name.isEmpty) {
      throw Exception('All fields are required.');
    }



    final credential = await _auth.createUserWithEmailAndPassword(
      email: student.email,
      password: password,
    );

    final uid = credential.user!.uid;
    final newStudent = Student(
      uid: uid,
      email: student.email,
      studentId: student.studentId,
      name: student.name,
      course: student.course,
      year: student.year,
    );

    // Persist profile to Firestore.
    await _db.collection('users').doc(uid).set({
      ...newStudent.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return newStudent;
  }

  /// Signs out the current user.
  Future<void> logout() => _auth.signOut();

  // ── Profile ──────────────────────────────────────────────────────────────

  /// Fetches the student profile from Firestore for the given [uid].
  Future<Student> _fetchStudentProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();

    if (!doc.exists) {
      throw Exception('Profile not found. Please contact support.');
    }

    return Student.fromFirestore(doc.data()!, uid);
  }

  /// Public accessor used by [AuthProvider] to reload the profile after login.
  Future<Student?> fetchProfile(String uid) async {
    try {
      return await _fetchStudentProfile(uid);
    } catch (_) {
      return null;
    }
  }
}
