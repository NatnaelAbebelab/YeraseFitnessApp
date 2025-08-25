import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../bloc/todo/todo_bloc.dart';
import '../../data/todo_model.dart';
import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/text_field_widget.dart';
import '../widgets/text_widget.dart';

const uuid = Uuid();

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> with TickerProviderStateMixin {
  final taskNameController = TextEditingController();
  late TodoBloc _todoBloc;

  late TabController _tabController;
  final List<String> _daysOfWeek = [
    'All Tasks',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  String _selectedDayFilter = 'All Tasks';

  @override
  void initState() {
    super.initState();
    _todoBloc = BlocProvider.of<TodoBloc>(context, listen: false);

    int initialTabIndex = _daysOfWeek.indexOf(_selectedDayFilter);
    if (initialTabIndex == -1) initialTabIndex = 0;

    _tabController = TabController(
      length: _daysOfWeek.length,
      vsync: this,
      initialIndex: initialTabIndex,
    );

    _selectedDayFilter = _daysOfWeek[_tabController.index];

    _tabController.addListener(() {
      if (mounted && !_tabController.indexIsChanging) {
        setState(() {
          _selectedDayFilter = _daysOfWeek[_tabController.index];
        });
      }
    });
  }

  void _showTaskDialog({TodoModel? existingTodo}) {
    taskNameController.text = existingTodo?.name ?? '';
    DateTime? selectedDueDate = existingTodo?.dueDate;
    String? selectedDayForDialog = existingTodo?.dayOfWeek ??
        (_selectedDayFilter != 'All Tasks' ? _selectedDayFilter : null);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.grey[850],
        contentTextStyle: const TextStyle(color: Colors.white),
        title: TextWidget(
          text: existingTodo == null ? 'Add Task' : 'Edit Task',
          type: TextType.small,
          color: ColorName.primaryColor,
        ),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateDialog) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFieldWidget(
                  textColor: Colors.white,
                  hintText: 'Task Name',
                  hintTextColor: Colors.white54,
                  controller: taskNameController,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Day of Week (Optional)',
                    labelStyle: const TextStyle(color: Colors.white54),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                    focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: ColorName.primaryColor)),
                  ),
                  dropdownColor: Colors.grey[800],
                  value: selectedDayForDialog,
                  items: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
                      .map((day) => DropdownMenuItem(
                    value: day,
                    child: TextWidget(text: day, color: Colors.white, type: TextType.small),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setStateDialog(() {
                      selectedDayForDialog = value;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  icon: Icon(Icons.calendar_today, color: ColorName.primaryColor),
                  label: TextWidget(
                    text: selectedDueDate == null
                        ? 'Set Due Date (Optional)'
                        : 'Due: ${DateFormat.yMd().format(selectedDueDate!)}',
                    color: Colors.white,
                    type: TextType.small,
                  ),
                  onPressed: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDueDate ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                      builder: (context, child) {
                        return Theme(
                          data: ThemeData.dark().copyWith(
                            colorScheme: ColorScheme.dark(
                              primary: ColorName.primaryColor,
                              onPrimary: Colors.black,
                              surface: Colors.grey[800]!,
                              onSurface: Colors.white,
                            ),
                            dialogBackgroundColor: Colors.grey[850],
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null && picked != selectedDueDate) {
                      setStateDialog(() {
                        selectedDueDate = picked;
                      });
                    }
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const TextWidget(
              text: 'Cancel',
              type: TextType.small,
              color: Colors.white70,
            ),
          ),
          TextButton(
            onPressed: () {
              if (taskNameController.text.isNotEmpty) {
                final String currentId = existingTodo?.id ?? uuid.v4();
                final String taskName = taskNameController.text;
                final DateTime createdAt = existingTodo?.createdAt ?? DateTime.now();

                String? taskDayOfWeek = selectedDayForDialog;
                if (existingTodo == null && taskDayOfWeek == null && _selectedDayFilter != 'All Tasks') {
                  taskDayOfWeek = _selectedDayFilter;
                }

                if (existingTodo == null) {
                  final newTodo = TodoModel(
                    id: currentId,
                    name: taskName,
                    createdAt: createdAt,
                    dueDate: selectedDueDate,
                    dayOfWeek: taskDayOfWeek,
                    isCompleted: false,
                  );
                  _todoBloc.add(AddTodoEvent(todo: newTodo));
                } else {
                  final updatedTodo = existingTodo.copyWith(
                    name: taskName,
                    dueDate: selectedDueDate,
                    dayOfWeek: taskDayOfWeek,
                  );
                  _todoBloc.add(UpdateTodoEvent(updatedTodo: updatedTodo));
                }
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

  void _deleteTodo(TodoModel todo) {
    _todoBloc.add(DeleteTodoEvent(todo: todo));
  }

  void _toggleComplete(TodoModel todo) {
    _todoBloc.add(ToggleTodoCompletionEvent(todo: todo));
  }

  @override
  void dispose() {
    taskNameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          SafeArea(
            child: _buildMainPage(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: ColorName.primaryColor,
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildMainPage() {
    return Column(
      children: [
        _buildAppBar(),
        _buildDaySelector(),
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            bloc: _todoBloc,
            builder: (context, state) {
              final allTasks = state.todos;
              List<TodoModel> tasksForSelectedFilter;

              if (_selectedDayFilter == 'All Tasks') {
                tasksForSelectedFilter = allTasks;
              } else {
                tasksForSelectedFilter = allTasks.where((task) => task.dayOfWeek == _selectedDayFilter).toList();
              }

              final activeTasks = tasksForSelectedFilter.where((t) => !t.isCompleted).toList();
              final completedTasks = tasksForSelectedFilter.where((t) => t.isCompleted).toList();

              if (allTasks.isEmpty) {
                return Center(
                  child: TextWidget(
                    text: 'No tasks added yet.\nTap the "+" button to add your first task!',
                    type: TextType.small,
                    color: Colors.white70,
                    textAlign: TextAlign.center,
                  ),
                );
              }

              if (tasksForSelectedFilter.isEmpty && allTasks.isNotEmpty) {
                return Center(
                  child: TextWidget(
                    text: 'No tasks for $_selectedDayFilter.',
                    type: TextType.small,
                    color: Colors.white70,
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                children: [
                  if (activeTasks.isNotEmpty) ...[
                    _buildTaskSectionTitle('Active Tasks'),
                    ...activeTasks.map((todo) => _buildTodoTile(todo)),
                  ],
                  if (completedTasks.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildTaskSectionTitle('Completed Tasks'),
                    ...completedTasks.map((todo) => _buildTodoTile(todo)),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 10),
      child: Row(
        children: [
          if (context.canPop())
            GestureDetector(
              onTap: () => context.pop(),
              child: Icon(Icons.arrow_back_ios_new, color: ColorName.primaryColor),
            ),
          if (context.canPop()) const SizedBox(width: 20),
          TextWidget(
            text: 'To Do List',
            color: ColorName.primaryColor,
            fontSize: 22,
            weight: FontWeight.bold,
          ),
          const Spacer(),
          SvgPicture.asset(
            Assets.svgs.yeraseIcon,
            colorFilter: ColorFilter.mode(ColorName.primaryColor, BlendMode.srcIn),
            width: 35,
            height: 35,
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      labelColor: ColorName.primaryColor,
      unselectedLabelColor: Colors.white70,
      indicatorColor: ColorName.primaryColor,
      indicatorWeight: 3,
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
      tabAlignment: TabAlignment.start,
      tabs: _daysOfWeek.map((day) => Tab(text: day)).toList(),
    );
  }

  Widget _buildTaskSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0, bottom: 10.0),
      child: TextWidget(
        text: title,
        color: Colors.white,
        fontSize: 18,
        weight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTodoTile(TodoModel todo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(todo.id),
        background: _buildSwipeActionRight(),
        secondaryBackground: _buildSwipeActionLeft(),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            _showTaskDialog(existingTodo: todo);
            return false;
          } else if (direction == DismissDirection.endToStart) {
            return await showDialog<bool>(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: Colors.grey[850],
                  title: const TextWidget(text: "Confirm Delete", color: Colors.white, type: TextType.small),
                  content: TextWidget(text: "Are you sure you want to delete '${todo.name}'?", color: Colors.white70, type: TextType.small),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const TextWidget(text: "Cancel", color: Colors.white70, type: TextType.small),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const TextWidget(text: "Delete", color: Colors.redAccent, type: TextType.small),
                    ),
                  ],
                );
              },
            ) ?? false;
          }
          return false;
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            _deleteTodo(todo);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: TextWidget(text: '${todo.name} deleted', color: Colors.white),
                  backgroundColor: Colors.redAccent,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          }
        },
        child: ListTile(
          onTap: () => _toggleComplete(todo),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: todo.isCompleted ? Colors.grey[800]?.withOpacity(0.6) : Colors.white.withOpacity(0.15),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: TextWidget(
            text: todo.name,
            color: todo.isCompleted ? Colors.white54 : Colors.white,
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            decorationColor: Colors.white54,
            decorationThickness: 1.5,
          ),
          subtitle: (todo.dueDate != null || (todo.dayOfWeek != null && _selectedDayFilter == 'All Tasks'))
              ? Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (todo.dayOfWeek != null && _selectedDayFilter == 'All Tasks') ...[
                  Icon(Icons.calendar_view_week_outlined, size: 14, color: todo.isCompleted ? Colors.white38 : Colors.white70),
                  const SizedBox(width: 4),
                  TextWidget(text: todo.dayOfWeek!, type: TextType.small, color: todo.isCompleted ? Colors.white38 : Colors.white70),
                  if (todo.dueDate != null) const SizedBox(width: 8),
                ],
                if (todo.dueDate != null) ...[
                  Icon(Icons.event_note_outlined, size: 14, color: todo.isCompleted ? Colors.white38 : Colors.white70),
                  const SizedBox(width: 4),
                  TextWidget(text: DateFormat.MMMd().format(todo.dueDate!), type: TextType.small, color: todo.isCompleted ? Colors.white38 : Colors.white70),
                ]
              ].where((widget) => !(widget is SizedBox && widget.width == 0)).toList(),
            ),
          )
              : null,
          trailing: Checkbox(
            value: todo.isCompleted,
            onChanged: (value) => _toggleComplete(todo),
            activeColor: ColorName.primaryColor,
            checkColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            side: MaterialStateBorderSide.resolveWith(
                  (states) {
                if (states.contains(MaterialState.selected)) {
                  return BorderSide(width: 1.5, color: ColorName.primaryColor);
                }
                return const BorderSide(width: 1.5, color: Colors.white54);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeActionLeft() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.redAccent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextWidget(text: 'Delete', color: Colors.white, type: TextType.small),
          SizedBox(width: 8),
          Icon(Icons.delete_sweep_outlined, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildSwipeActionRight() {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.edit_note_outlined, color: Colors.white),
          SizedBox(width: 8),
          TextWidget(text: 'Edit', color: Colors.white, type: TextType.small),
        ],
      ),
    );
  }
}
