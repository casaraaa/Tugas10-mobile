import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tugas10/models/todo.dart';
import 'package:tugas10/services/todo_repository.dart';
import 'package:tugas10/theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.user});

  final User user;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _input = TextEditingController();
  late final TodoRepository _repo = TodoRepository(widget.user.uid);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final task = _input.text.trim();
    if (task.isEmpty) return;

    _input.clear();
    await _repo.add(task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.slate,
        foregroundColor: Colors.white,
        leading: const Icon(Icons.assignment_outlined),
        title: const Text('Daftar Tugas Anda'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: FirebaseAuth.instance.signOut,
            icon: const Icon(Icons.logout, color: AppColors.amber),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            const SizedBox(height: 14),
            _TaskInput(controller: _input, onAdd: _addTask),
            const SizedBox(height: 20),
            Text(
              'Daftar Tugas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<Todo>>(
                stream: _repo.watch(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Gagal memuat tugas:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final todos = snapshot.data!;
                  if (todos.isEmpty) {
                    return const Center(child: Text('Belum Ada Tugas'));
                  }

                  return ListView.separated(
                    itemCount: todos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => _TodoTile(
                      todo: todos[i],
                      onToggle: (v) => _repo.setDone(todos[i].id, v),
                      onDelete: () => _repo.remove(todos[i].id),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.slate,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(Icons.task_alt, color: AppColors.amber, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola Tugasmu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Catat supaya inget tugas Anda',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskInput extends StatelessWidget {
  const _TaskInput({required this.controller, required this.onAdd});

  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onAdd(),
            decoration: const InputDecoration(
              hintText: 'Masukkan tugas Anda',
              prefixIcon: Icon(Icons.edit_outlined),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          tooltip: 'Tambah tugas',
          onPressed: onAdd,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.amber,
            foregroundColor: Colors.black87,
            minimumSize: const Size(52, 52),
          ),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  final Todo todo;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = todo.isDone;

    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.blueGrey.shade100),
      ),
      child: ListTile(
        leading: Checkbox(
          value: done,
          activeColor: AppColors.slate,
          onChanged: (v) => onToggle(v ?? false),
        ),
        title: Text(
          todo.task,
          style: TextStyle(
            decoration: done ? TextDecoration.lineThrough : null,
            color: done ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: Text(done ? 'Tugas Selesai' : 'Belum Selesai'),
        trailing: IconButton(
          tooltip: 'Hapus',
          icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
