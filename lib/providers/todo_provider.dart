import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:banzon_gradeapp/models/task_model.dart';
import 'package:uuid/uuid.dart';

class TodoProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  String? _userId;
  List<TaskModel> _tasks = [];
  StreamSubscription<QuerySnapshot>? _tasksSubscription;

  // ── Getters ──────────────────────────────────────────────────────────────

  List<TaskModel> get tasks => _tasks;

  List<TaskModel> get incompleteOnlyTasks =>
      _tasks.where((t) => t.status == TaskStatus.incomplete).toList();

  List<TaskModel> get inProgressTasks =>
      _tasks.where((t) => t.status == TaskStatus.inProgress).toList();

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.complete).toList();

  // ── Called by ChangeNotifierProxyProvider when AuthProvider changes ───────

  void updateUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;

    // Cancel any existing listener before switching users.
    _tasksSubscription?.cancel();
    _tasks = [];

    if (_userId != null) {
      _subscribeToTasks();
    } else {
      notifyListeners();
    }
  }

  // ── Real-time Firestore listener ─────────────────────────────────────────

  void _subscribeToTasks() {
    _tasksSubscription = _db
        .collection('tasks')
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .listen((snapshot) {
      _tasks = snapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();
      _sortTasks();
      notifyListeners();
    }, onError: (error) {
      print('Error loading tasks: $error');
    });
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────

  Future<void> addTask(
    String title,
    DateTime dueDate, {
    TaskStatus status = TaskStatus.incomplete,
  }) async {
    if (title.isEmpty || _userId == null) return;

    final newTask = TaskModel(
      id: _uuid.v4(),
      userId: _userId!,
      title: title,
      dueDate: dueDate,
      status: status,
    );

    await _db.collection('tasks').doc(newTask.id).set(newTask.toFirestore());
    // The real-time listener will update _tasks automatically.
  }

  Future<void> updateTaskStatus(String id, TaskStatus newStatus) async {
    await _db.collection('tasks').doc(id).update({
      'status': newStatus.toJson(),
    });
  }

  Future<void> updateTaskDetails(String id, String newTitle, DateTime newDueDate, TaskStatus newStatus) async {
    await _db.collection('tasks').doc(id).update({
      'title': newTitle,
      'dueDate': newDueDate.toIso8601String(),
      'status': newStatus.toJson(),
    });
  }

  Future<void> removeTask(String id) async {
    await _db.collection('tasks').doc(id).delete();
  }

  // ── Sorting ──────────────────────────────────────────────────────────────

  void _sortTasks() {
    _tasks.sort((a, b) {
      if (a.status == b.status) {
        return a.dueDate.compareTo(b.dueDate);
      }
      return _statusPriority(a.status).compareTo(_statusPriority(b.status));
    });
  }

  int _statusPriority(TaskStatus status) {
    switch (status) {
      case TaskStatus.inProgress:
        return 0;
      case TaskStatus.incomplete:
        return 1;
      case TaskStatus.complete:
        return 2;
    }
  }

  // ── Disposal ─────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}
