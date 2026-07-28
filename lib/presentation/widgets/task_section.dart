import 'package:flutter/material.dart';
import 'package:yerase/data/todo_model.dart';

class TaskSection extends StatelessWidget {
  // Use public name if in separate file
  final String title;
  final List<TodoModel> tasks;
  final void Function(TodoModel) onEdit;
  final void Function(TodoModel) onToggle;
  final void Function(TodoModel) onDelete;

  const TaskSection({
    super.key,
    required this.title,
    required this.tasks,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(title,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (_, index) {
                final todo = tasks[index];
                return Dismissible(
                  key: ValueKey(todo.createdAt.toIso8601String()),
                  background: Container(
                    color: Colors.blue,
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.only(left: 20),
                    child: Icon(Icons.edit, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      onEdit(todo);
                      return false; // Don't dismiss, just edit
                    }
                    if (direction == DismissDirection.endToStart) {
                      onDelete(todo);
                      return true; // Dismiss => delete task
                    }
                    return false;
                  },
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (_) => onToggle(todo),
                    ),
                    title: Text(todo.name),
                    subtitle:
                        Text(todo.createdAt.toLocal().toString().split(' ')[0]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
