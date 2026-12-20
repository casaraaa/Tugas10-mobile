import 'package:cloud_firestore/cloud_firestore.dart';

class Todo {
  const Todo({required this.id, required this.task, required this.isDone});

  final String id;
  final String task;
  final bool isDone;

  factory Todo.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Todo(
      id: doc.id,
      task: (data['task'] as String?) ?? 'Tugas tanpa nama',
      isDone: (data['isDone'] as bool?) ?? false,
    );
  }
}
