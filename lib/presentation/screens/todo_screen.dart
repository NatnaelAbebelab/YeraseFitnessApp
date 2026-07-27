import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../bloc/todo/todo_bloc.dart';
import '../../data/todo_model.dart';
import '../../gen/colors.gen.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/text_field_widget.dart';
import '../widgets/text_widget.dart';
import 'package:yerase/core/settings/settings.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;

const uuid = Uuid();

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> with TickerProviderStateMixin {
  final taskNameController = TextEditingController();
  late TodoBloc _todoBloc;
  String? _currentUserEmailOnScreen;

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
    _fetchUserAndInitializeBloc();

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
        if (_selectedDayFilter != _daysOfWeek[_tabController.index]) {
          setState(() {
            _selectedDayFilter = _daysOfWeek[_tabController.index];
          });
        }
      }
    });
  }

  Future<void> _fetchUserAndInitializeBloc() async {
    final email = await Settings.getUserEmail();
    if (mounted) {
      setState(() {
        _currentUserEmailOnScreen = email;
      });
      _todoBloc.add(UserChangedEvent(email: email));
    }
  }

  @override
  void dispose() {
    taskNameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  DateTime _getDateForDayOfWeek(String dayName, DateTime referenceDate) {
    if (!_daysOfWeek.sublist(1).contains(dayName)) {
      return DateTime(
          referenceDate.year, referenceDate.month, referenceDate.day);
    }
    int targetWeekday;
    switch (dayName) {
      case 'Monday':
        targetWeekday = DateTime.monday;
        break;
      case 'Tuesday':
        targetWeekday = DateTime.tuesday;
        break;
      case 'Wednesday':
        targetWeekday = DateTime.wednesday;
        break;
      case 'Thursday':
        targetWeekday = DateTime.thursday;
        break;
      case 'Friday':
        targetWeekday = DateTime.friday;
        break;
      case 'Saturday':
        targetWeekday = DateTime.saturday;
        break;
      case 'Sunday':
        targetWeekday = DateTime.sunday;
        break;
      default:
        return DateTime(
            referenceDate.year, referenceDate.month, referenceDate.day);
    }
    DateTime resultDate = referenceDate;
    int currentWeekday = resultDate.weekday;
    resultDate =
        resultDate.subtract(Duration(days: currentWeekday - DateTime.monday));
    resultDate =
        resultDate.add(Duration(days: targetWeekday - DateTime.monday));
    return DateTime(resultDate.year, resultDate.month, resultDate.day);
  }

  void _showTaskDialog({TodoModel? existingTodo}) {
    taskNameController.text = existingTodo?.name ?? '';
    DateTime? selectedDueDate = existingTodo?.dueDate;
    String? selectedDayForDialog = existingTodo?.dayOfWeek;

    if (existingTodo == null && _selectedDayFilter != 'All Tasks') {
      selectedDayForDialog = _selectedDayFilter;
      selectedDueDate =
          _getDateForDayOfWeek(selectedDayForDialog, DateTime.now());
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.grey[850],
        contentTextStyle: const TextStyle(color: Colors.white),
        title: TextWidget(
          text: existingTodo == null ? 'Add New Task' : 'Edit Task',
          type: TextType.small,
          color: ColorName.primaryColor,
        ),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateDialog) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFieldWidget(
                    textColor: Colors.white,
                    hintText: 'Task Name',
                    hintTextColor: Colors.white54,
                    controller: taskNameController,
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Day of Week (Sets Due Date for This Week)',
                      labelStyle: const TextStyle(color: Colors.white54),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white54),
                      ),
                      focusedBorder: UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: ColorName.primaryColor)),
                      errorStyle: TextStyle(color: Colors.redAccent[100]),
                    ),
                    dropdownColor: Colors.grey[800],
                    initialValue: selectedDayForDialog,
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: TextWidget(
                            text: 'None (Use Manual Due Date)',
                            color: Colors.white70,
                            type: TextType.small),
                      ),
                      ..._daysOfWeek
                          .where((day) => day != 'All Tasks')
                          .map((day) => DropdownMenuItem(
                                value: day,
                                child: TextWidget(
                                    text: day,
                                    color: Colors.white,
                                    type: TextType.small),
                              ))
                    ].toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedDayForDialog = value;
                        if (value != null) {
                          selectedDueDate =
                              _getDateForDayOfWeek(value, DateTime.now());
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 15),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10)),
                    icon: Icon(Icons.calendar_today_outlined,
                        color: ColorName.primaryColor, size: 20),
                    label: TextWidget(
                      text: selectedDueDate == null
                          ? (existingTodo == null
                              ? 'Set Due Date (Required)'
                              : 'Set Due Date (Optional)')
                          : 'Due: ${DateFormat.yMMMd().format(selectedDueDate!)}',
                      color: selectedDueDate == null && existingTodo == null
                          ? Colors.orangeAccent[100]!
                          : Colors.white,
                      type: TextType.small,
                    ),
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDueDate ?? DateTime.now(),
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 30)),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365 * 2)),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: ColorScheme.dark(
                                primary: ColorName.primaryColor,
                                onPrimary: Colors.black,
                                surface: Colors.grey[800]!,
                                onSurface: Colors.white,
                              ),
                              dialogTheme: DialogThemeData(
                                  backgroundColor: Colors.grey[850]),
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
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const TextWidget(
                text: 'Cancel', type: TextType.small, color: Colors.white70),
          ),
          TextButton(
            onPressed: () {
              final String taskName = taskNameController.text.trim();
              if (taskName.isEmpty) {
                app_snackbar.showSnackBar(context, "Task name cannot be empty.",
                    isError: true);
                return;
              }

              if (existingTodo == null && selectedDueDate == null) {
                app_snackbar.showSnackBar(
                    context, "Due date is required for new tasks.",
                    isError: true);
                return;
              }

              final String currentId = existingTodo?.id ?? uuid.v4();
              final DateTime createdAt =
                  existingTodo?.createdAt ?? DateTime.now();
              final modelToSave = TodoModel(
                id: currentId,
                name: taskName,
                createdAt: createdAt,
                dueDate: selectedDueDate,
                dayOfWeek: selectedDayForDialog,
                isCompleted: existingTodo?.isCompleted ?? false,
              );

              if (existingTodo == null) {
                _todoBloc.add(AddTodoEvent(todo: modelToSave));
                app_snackbar.showSnackBar(
                    context, "'${modelToSave.name}' added.");
              } else {
                _todoBloc.add(UpdateTodoEvent(updatedTodo: modelToSave));
                app_snackbar.showSnackBar(
                    context, "'${modelToSave.name}' updated.");
              }
              Navigator.of(dialogContext).pop();
              taskNameController.clear();
            },
            child: TextWidget(
                text: 'Save',
                type: TextType.small,
                color: ColorName.primaryColor),
          ),
        ],
      ),
    );
  }

  void _deleteTodo(TodoModel todo) {
    _todoBloc.add(DeleteTodoEvent(todo: todo));
  }

  void _toggleComplete(TodoModel todo) {
    String taskName = todo.name;
    bool wasCompleted = todo.isCompleted;
    _todoBloc.add(ToggleTodoCompletionEvent(todo: todo));
    app_snackbar.showSnackBar(
        context,
        wasCompleted
            ? "'$taskName' marked as active."
            : "'$taskName' marked as completed.");
  }

  PreferredSizeWidget _buildTopAppBar() {
    return AppBar(
      title: const TextWidget(
        text: 'My Tasks',
        color: Colors.white,
        fontSize: 20,
        weight: FontWeight.w600,
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: ColorName.primaryColor,
        labelColor: ColorName.primaryColor,
        unselectedLabelColor: Colors.white70,
        splashFactory: NoSplash.splashFactory,
        dividerColor: Colors.transparent,
        isScrollable: true,
        indicatorWeight: 3,
        labelStyle: const TextStyle(
          fontSize: 15,
          fontFamily: 'Lato',
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontFamily: 'Lato',
          fontWeight: FontWeight.w600,
        ),
        tabAlignment: TabAlignment.start,
        tabs: _daysOfWeek.map((day) => Tab(text: day)).toList(),
      ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildTopAppBar(),
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          SafeArea(
            child: BlocConsumer<TodoBloc, TodoState>(
              listener: (context, state) {
                if (state.errorMessage?.contains("Please log in") ?? false) {
                  if (_currentUserEmailOnScreen != null) {
                    setState(() {
                      _currentUserEmailOnScreen = null;
                    });
                  }
                }
              },
              builder: (context, state) {
                if (state.errorMessage?.contains("Please log in") ?? false) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_off_outlined,
                            size: 60, color: Colors.white70),
                        const SizedBox(height: 16),
                        const TextWidget(
                          text: "Please log in to manage your tasks.",
                          color: Colors.white70,
                          type: TextType.small,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            log("Navigate to login screen");
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: ColorName.primaryColor),
                          child: const TextWidget(
                              text: "Login",
                              color: Colors.black,
                              type: TextType.small),
                        )
                      ],
                    ),
                  );
                }

                final bool isUserLikelyLoggedIn =
                    _currentUserEmailOnScreen != null &&
                        _currentUserEmailOnScreen!.isNotEmpty;
                if (state.isLoading &&
                    state.todos.isEmpty &&
                    isUserLikelyLoggedIn) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: ColorName.primaryColor));
                }

                if (state.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextWidget(
                          text: 'Error: ${state.errorMessage}',
                          color: Colors.redAccent,
                          type: TextType.small,
                          textAlign: TextAlign.center),
                    ),
                  );
                }
                return _buildMainPageContentWithData(state.todos);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: (_currentUserEmailOnScreen != null &&
                _currentUserEmailOnScreen!.isNotEmpty)
            ? ColorName.primaryColor
            : Colors.grey[700],
        onPressed: (_currentUserEmailOnScreen != null &&
                _currentUserEmailOnScreen!.isNotEmpty)
            ? () => _showTaskDialog()
            : () => app_snackbar.showSnackBar(
                context, "Please log in to add tasks.",
                isError: true),
        tooltip: (_currentUserEmailOnScreen != null &&
                _currentUserEmailOnScreen!.isNotEmpty)
            ? 'Add Task'
            : 'Login to add tasks',
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildMainPageContentWithData(List<TodoModel> allTasksFromBloc) {
    List<TodoModel> tasksForSelectedFilter;
    DateTime now = DateTime.now();

    if (_selectedDayFilter == 'All Tasks') {
      tasksForSelectedFilter = allTasksFromBloc;
    } else {
      DateTime expectedDateForFilter =
          _getDateForDayOfWeek(_selectedDayFilter, now);
      tasksForSelectedFilter = allTasksFromBloc.where((task) {
        if (task.dueDate == null) return false;
        return task.dueDate!.year == expectedDateForFilter.year &&
            task.dueDate!.month == expectedDateForFilter.month &&
            task.dueDate!.day == expectedDateForFilter.day;
      }).toList();
    }

    final activeTasks =
        tasksForSelectedFilter.where((t) => !t.isCompleted).toList();
    final completedTasks =
        tasksForSelectedFilter.where((t) => t.isCompleted).toList();

    if (tasksForSelectedFilter.isEmpty) {
      if (allTasksFromBloc.isEmpty && _selectedDayFilter == 'All Tasks') {
        return Center(
          child: TextWidget(
            text:
                'No tasks added yet.\nTap the "+" button to add your first task!',
            type: TextType.small,
            color: Colors.white70,
            textAlign: TextAlign.center,
          ),
        );
      } else if (_selectedDayFilter != 'All Tasks') {
        return Center(
          child: TextWidget(
            text: 'No tasks due on $_selectedDayFilter for the current week.',
            type: TextType.small,
            color: Colors.white70,
            textAlign: TextAlign.center,
          ),
        );
      } else {
        return Center(
          child: TextWidget(
            text: 'No tasks match the current view.',
            type: TextType.small,
            color: Colors.white70,
            textAlign: TextAlign.center,
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      children: [
        if (activeTasks.isNotEmpty) ...[
          _buildTaskSectionTitle('Active Tasks'),
          ...activeTasks.map((todo) => _buildTodoTile(todo)),
        ],
        if (completedTasks.isNotEmpty) ...[
          if (activeTasks.isNotEmpty) const SizedBox(height: 20),
          _buildTaskSectionTitle('Completed Tasks'),
          ...completedTasks.map((todo) => _buildTodoTile(todo)),
        ],
      ],
    );
  }

  Widget _buildTodoTile(TodoModel todo) {
    bool isSpecificWeekDayTab = _selectedDayFilter != 'All Tasks';
    DateTime? expectedDateForThisTab;
    if (isSpecificWeekDayTab) {
      expectedDateForThisTab =
          _getDateForDayOfWeek(_selectedDayFilter, DateTime.now());
    }

    bool hideDateSubtitleOnDayTab = false;
    if (isSpecificWeekDayTab &&
        todo.dueDate != null &&
        expectedDateForThisTab != null &&
        todo.dueDate!.year == expectedDateForThisTab.year &&
        todo.dueDate!.month == expectedDateForThisTab.month &&
        todo.dueDate!.day == expectedDateForThisTab.day) {
      hideDateSubtitleOnDayTab = true;
    }

    List<Widget> subtitleChildren = [];
    if (!hideDateSubtitleOnDayTab && todo.dueDate != null) {
      subtitleChildren.add(Icon(Icons.event_note_outlined,
          size: 14, color: todo.isCompleted ? Colors.white38 : Colors.white70));
      subtitleChildren.add(const SizedBox(width: 4));
      String formattedDateString =
          DateFormat('EEE MMM d, y').format(todo.dueDate!);
      subtitleChildren.add(TextWidget(
          text: formattedDateString,
          type: TextType.small,
          color: todo.isCompleted ? Colors.white38 : Colors.white70));
    } else if (!hideDateSubtitleOnDayTab &&
        todo.dueDate == null &&
        todo.dayOfWeek != null &&
        todo.dayOfWeek!.isNotEmpty &&
        _selectedDayFilter == 'All Tasks') {
      subtitleChildren.add(Icon(Icons.calendar_view_week_outlined,
          size: 14, color: todo.isCompleted ? Colors.white38 : Colors.white70));
      subtitleChildren.add(const SizedBox(width: 4));
      subtitleChildren.add(TextWidget(
          text: todo.dayOfWeek!,
          type: TextType.small,
          color: todo.isCompleted ? Colors.white38 : Colors.white70));
    }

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
                    builder: (BuildContext context) => AlertDialog(
                          backgroundColor: Colors.grey[850],
                          title: const TextWidget(
                              text: "Confirm Delete",
                              color: Colors.white,
                              type: TextType.small),
                          content: TextWidget(
                              text:
                                  "Are you sure you want to delete '${todo.name}'?",
                              color: Colors.white70,
                              type: TextType.small),
                          actions: <Widget>[
                            TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const TextWidget(
                                    text: "Cancel",
                                    color: Colors.white70,
                                    type: TextType.small)),
                            TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: const TextWidget(
                                    text: "Delete",
                                    color: Colors.redAccent,
                                    type: TextType.small)),
                          ],
                        )) ??
                false;
          }
          return false;
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            String taskName = todo.name;
            _deleteTodo(todo);
            app_snackbar.showSnackBar(context, "'$taskName' deleted.");
          }
        },
        child: ListTile(
          onTap: () => _toggleComplete(todo),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: todo.isCompleted
              ? Colors.grey[800]?.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.15),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: TextWidget(
              text: todo.name,
              color: todo.isCompleted ? Colors.white54 : Colors.white,
              decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
              decorationColor: Colors.white54,
              decorationThickness: 1.5),
          subtitle: subtitleChildren.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: subtitleChildren),
                )
              : null,
          trailing: Checkbox(
              value: todo.isCompleted,
              onChanged: (value) => _toggleComplete(todo),
              activeColor: ColorName.primaryColor,
              checkColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6)),
              side: WidgetStateBorderSide.resolveWith((states) => BorderSide(
                  width: 1.5,
                  color: states.contains(WidgetState.selected)
                      ? ColorName.primaryColor
                      : Colors.white54))),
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
