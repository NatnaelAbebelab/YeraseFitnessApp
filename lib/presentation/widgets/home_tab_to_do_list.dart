import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/todo/todo_bloc.dart';
import '../../data/todo_model.dart';
import '../../gen/colors.gen.dart';

class HomeWeeklyTodo extends StatefulWidget {
  final double height;

  const HomeWeeklyTodo({super.key, this.height = 320});

  @override
  State<HomeWeeklyTodo> createState() => _HomeWeeklyTodoState();
}

class _HomeWeeklyTodoState extends State<HomeWeeklyTodo>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _todayIndex = (DateTime.now().weekday % 7);
  final List<String> weekDays = ["S", "M", "T", "W", "T", "F", "S"];
  final double _tabCircleDiameter = 40.0;
  Map<int, List<Map<String, dynamic>>> _tasksByDay = {};

  DateTime get _startOfWeekSunday {
    DateTime now = DateTime.now();
    return now.subtract(Duration(days: now.weekday % 7));
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: weekDays.length,
      vsync: this,
      initialIndex: _todayIndex,
    );
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });

    final todoState = BlocProvider.of<TodoBloc>(context, listen: false).state;
    if (todoState.todos.isNotEmpty && todoState.errorMessage == null) {
      _processTasks(todoState.todos);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _processTasks(List<TodoModel> allTodos) {
    Map<int, List<Map<String, dynamic>>> newTasksByDay = {};
    DateTime startOfWeek = _startOfWeekSunday;

    for (int i = 0; i < 7; i++) {
      newTasksByDay[i] = [];
      DateTime currentDayDate = startOfWeek.add(Duration(days: i));
      for (var todo in allTodos) {
        if (todo.dueDate != null &&
            todo.dueDate!.year == currentDayDate.year &&
            todo.dueDate!.month == currentDayDate.month &&
            todo.dueDate!.day == currentDayDate.day) {
          newTasksByDay[i]!.add({
            "id": todo.id,
            "title": todo.name,
            "done": todo.isCompleted,
          });
        }
      }
    }
    if (mounted) {
      setState(() {
        _tasksByDay = newTasksByDay;
      });
    }
  }

  Widget _buildTab(int index) {
    bool isSelected = _tabController.index == index;
    bool isToday = index == _todayIndex;
    Color textColor;
    Color circleFillColor = Colors.transparent;
    List<BoxShadow>? shadows;

    if (isSelected) {
      textColor = Colors.black;
      circleFillColor = ColorName.primaryColor.withValues(alpha: 0.9);
      shadows = null;
    } else if (isToday) {
      textColor = ColorName.primaryColor;
      circleFillColor = Colors.transparent;
      shadows = [
        BoxShadow(
          color: ColorName.primaryColor.withValues(alpha: 0.4),
          blurRadius: 8,
          spreadRadius: 0,
          offset: const Offset(0, 0),
        ),
      ];
    } else {
      textColor = Colors.grey.shade500;
      circleFillColor = Colors.transparent;
      shadows = null;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _tabCircleDiameter,
      height: _tabCircleDiameter,
      decoration: BoxDecoration(
        color: circleFillColor,
        shape: BoxShape.circle,
        boxShadow: shadows,
      ),
      alignment: Alignment.center,
      child: Text(
        weekDays[index],
        style: TextStyle(
          color: textColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness platformBrightness =
        MediaQuery.platformBrightnessOf(context);
    final bool isDarkMode = platformBrightness == Brightness.dark;
    const double lightModeIncompleteOpacity = 0.1;
    const double lightModeCompletedOpacity = 0.1;

    final Color defaultTextColor = isDarkMode ? Colors.white : Colors.white;
    final Color completedTextColor =
        isDarkMode ? Colors.white38 : Colors.white38;

    final Color tileBackgroundColor = isDarkMode
        ? ColorName.primaryColor.withValues(alpha: 0.1)
        : ColorName.primaryColor.withValues(alpha: lightModeIncompleteOpacity);

    final Color completedTileBackgroundColor = isDarkMode
        ? ColorName.primaryColor.withValues(alpha: 0.1)
        : ColorName.primaryColor.withValues(alpha: lightModeCompletedOpacity);

    return BlocListener<TodoBloc, TodoState>(
      listener: (context, state) {
        if (state.errorMessage == null && !state.isLoading) {
          _processTasks(state.todos);
        } else if (state.errorMessage != null) {
          print("HomeWeeklyTodo: Error from TodoBloc - ${state.errorMessage}");
        }
      },
      child: SizedBox(
        height: widget.height,
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.transparent,
              indicator: const BoxDecoration(),
              labelPadding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              splashFactory: NoSplash.splashFactory,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              tabs: List.generate(weekDays.length, (index) => _buildTab(index)),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: List.generate(weekDays.length, (dayIndexInTabBar) {
                  final tasks = _tasksByDay[dayIndexInTabBar] ?? [];
                  if (tasks.isEmpty) {
                    return Center(
                      child: Text(
                        "No tasks for this day.",
                        style: TextStyle(color: Colors.grey[500], fontSize: 16),
                      ),
                    );
                  }

                  return ReorderableListView.builder(
                    itemCount: tasks.length,
                    buildDefaultDragHandles: false,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) {
                          newIndex -= 1;
                        }
                        final item = tasks.removeAt(oldIndex);
                        tasks.insert(newIndex, item);
                      });
                    },
                    proxyDecorator:
                        (Widget child, int index, Animation<double> animation) {
                      return Material(
                        elevation: 6.0,
                        color: Colors.transparent,
                        shadowColor: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                        child: child,
                      );
                    },
                    itemBuilder: (context, idx) {
                      final task = tasks[idx];
                      final bool isDone = task["done"] as bool;

                      return Card(
                        key: ValueKey(task["id"]),
                        elevation: isDone ? 1.0 : 2.0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: isDone
                            ? completedTileBackgroundColor
                            : tileBackgroundColor,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            final todoBloc = BlocProvider.of<TodoBloc>(context,
                                listen: false);
                            final originalTodo = todoBloc.state.todos
                                .firstWhere((t) => t.id == task["id"],
                                    orElse: () => TodoModel(
                                        id: '',
                                        name: 'Unknown Task',
                                        createdAt: DateTime.now()));
                            if (originalTodo.id.isNotEmpty) {
                              todoBloc.add(ToggleTodoCompletionEvent(
                                  todo: originalTodo));
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ReorderableDragStartListener(
                                  index: idx,
                                  child: const Padding(
                                    padding:
                                        EdgeInsets.only(right: 8.0, left: 4.0),
                                    child: Icon(Icons.drag_indicator,
                                        color: Colors.grey, size: 20),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Text(
                                      task["title"],
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                        color: isDone
                                            ? completedTextColor
                                            : defaultTextColor,
                                        decorationColor: completedTextColor,
                                        decorationThickness: 1.5,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: 1.1,
                                  child: Checkbox(
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6)),
                                    value: isDone,
                                    onChanged: (value) {
                                      final todoBloc =
                                          BlocProvider.of<TodoBloc>(context,
                                              listen: false);
                                      final originalTodo = todoBloc.state.todos
                                          .firstWhere((t) => t.id == task["id"],
                                              orElse: () => TodoModel(
                                                  id: '',
                                                  name: 'Unknown Task',
                                                  createdAt: DateTime.now()));
                                      if (originalTodo.id.isNotEmpty) {
                                        todoBloc.add(ToggleTodoCompletionEvent(
                                            todo: originalTodo));
                                      }
                                    },
                                    activeColor: ColorName.primaryColor,
                                    checkColor: Colors.black,
                                    side: WidgetStateBorderSide.resolveWith(
                                      (states) {
                                        if (states
                                            .contains(WidgetState.selected)) {
                                          return BorderSide(
                                              width: 1.5,
                                              color: ColorName.primaryColor);
                                        }
                                        return BorderSide(
                                            width: 1.5, color: Colors.white54);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
