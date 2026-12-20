import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tugas10/models/todo.dart';

/// Akses data to-do milik satu pengguna: users/{uid}/todos.
class TodoRepository {
  TodoRepository(this.uid);

  final String uid;

  CollectionReference<Map<String, dynamic>> get _todos => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('todos');

  Stream<List<Todo>> watch() {
    return _todos
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Todo.fromDoc).toList());
  }

  Future<void> add(String task) {
    return _todos.add({
      'task': task,
      'createdAt': Timestamp.now(),
      'isDone': false,
    });
  }

  Future<void> setDone(String id, bool value) {
    return _todos.doc(id).update({'isDone': value});
  }

  Future<void> remove(String id) => _todos.doc(id).delete();
}
