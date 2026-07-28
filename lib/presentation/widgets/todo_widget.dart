import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../bloc/todo/todo_bloc.dart';
import '../../data/todo_model.dart';
import '../../gen/colors.gen.dart';
import 'text_field_widget.dart';
import 'text_widget.dart';

const uuid = Uuid();

class TodoWidget extends StatefulWidget {
  const TodoWidget({super.key});

  @override
  State<TodoWidget> createState() => _TodoWidgetState();
}

class _TodoWidgetState extends State<TodoWidget> {
  final taskNameController = TextEditingController();
  List<TodoModel> selectedTodos = [];

  @override
  void initState() {
    super.initState();
  }

  void _showTaskDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.grey[850],
        contentTextStyle: const TextStyle(
          color: Colors.white,
        ),
        title: const TextWidget(
          text: 'Add Task',
          type: TextType.small,
          color: Colors.white,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFieldWidget(
              textColor: Colors.white,
              hintText: 'Task Name',
              hintTextColor: Colors.white54,
              controller: taskNameController,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: TextWidget(
              text: 'Cancel',
              type: TextType.small,
              color: ColorName.primaryColor,
            ),
          ),
          TextButton(
            onPressed: () {
              if (taskNameController.text.isNotEmpty) {
                context.read<TodoBloc>().add(
                      AddTodoEvent(
                        todo: TodoModel(
                          id: uuid.v4(),
                          name: taskNameController.text,
                          createdAt: DateTime.now(),
                          isCompleted: false,
                        ),
                      ),
                    );
                Navigator.of(dialogContext).pop();
                taskNameController.clear();
              }
            },
            child: TextWidget(
              text: 'Save',
              type: TextType.small,
              color: ColorName.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  void _onTileTap(TodoModel todo) {
    setState(() {
      if (selectedTodos.contains(todo)) {
        selectedTodos.remove(todo);
      } else {
        selectedTodos.add(todo);
      }
    });
  }

  void _onCheckboxChanged(TodoModel todo, bool? value) {
    context.read<TodoBloc>().add(ToggleTodoCompletionEvent(todo: todo));
  }

  @override
  void dispose() {
    taskNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildContent();
  }

  Widget _buildContent() {
    return Column(
      children: [
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const TextWidget(
                text: 'To Do List',
                color: Colors.white,
                fontSize: 20,
              ),
              TextButton(
                onPressed: _showTaskDialog,
                child: TextWidget(
                  text: 'Add Task',
                  color: ColorName.primaryColor,
                  type: TextType.small,
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              if (state.todos.isEmpty) {
                return Center(
                  child: TextWidget(
                    text: 'No Tasks Yet!',
                    type: TextType.small,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                );
              }
              return ListView.builder(
                itemCount: state.todos.length,
                itemBuilder: (context, index) {
                  final todo = state.todos[index];
                  return _buildTodoTile(todo);
                },
              );
            },
          ),
        )
      ],
    );
  }

  Widget _buildTodoTile(TodoModel todo) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        onTap: () {
          _onTileTap(todo);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey[700]!),
        ),
        tileColor: selectedTodos.contains(todo)
            ? ColorName.primaryColor.withValues(alpha: 0.3)
            : Colors.grey[800],
        title: TextWidget(
          text: todo.name,
          color: todo.isCompleted ? Colors.grey : Colors.white,
          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
        ),
        trailing: Checkbox(
          value: todo.isCompleted,
          onChanged: (value) {
            _onCheckboxChanged(todo, value);
          },
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          activeColor: ColorName.primaryColor,
          checkColor: Colors.black,
          side: WidgetStateBorderSide.resolveWith(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.selected)) {
                return BorderSide(width: 1.5, color: ColorName.primaryColor);
              }
              return BorderSide(width: 1.5, color: Colors.white54);
            },
          ),
        ),
      ),
    );
  }
}
