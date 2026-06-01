import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskStatus {
  incomplete,
  inProgress,
  complete;

  String toJson() => name;
  factory TaskStatus.fromJson(String json) => TaskStatus.values.byName(json);
}

class TaskModel {
  final String id;
  final String userId; // Firebase Auth UID of the owner
  final String title;
  final DateTime dueDate;
  final TaskStatus status;

  TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.dueDate,
    this.status = TaskStatus.incomplete,
  });

  bool get isCompleted => status == TaskStatus.complete;

  // ── Firestore serialisation ─────────────────────────────────────────────
  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      status: data['status'] != null
          ? TaskStatus.fromJson(data['status'])
          : TaskStatus.incomplete,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'dueDate': Timestamp.fromDate(dueDate),
      'status': status.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // ── copyWith ────────────────────────────────────────────────────────────
  TaskModel copyWith({
    String? id,
    String? userId,
    String? title,
    DateTime? dueDate,
    TaskStatus? status,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
    );
  }
}
