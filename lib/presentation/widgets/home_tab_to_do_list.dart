import 'package:flutter/material.dart';
import '../../gen/colors.gen.dart'; // Assuming ColorName.primaryColor is defined here

class HomeWeeklyTodo extends StatefulWidget {
  final double height;

  const HomeWeeklyTodo({super.key, this.height = 320});

  @override
  State<HomeWeeklyTodo> createState() => _HomeWeeklyTodoState();
}

class _HomeWeeklyTodoState extends State<HomeWeeklyTodo>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _todayIndex = DateTime.now().weekday % 7; // 0 for Sunday, 1 for Monday, ..., 6 for Saturday
  final List<String> weekDays = ["S", "M", "T", "W", "T", "F", "S"]; // Assuming Sunday is the first day
  final double _tabCircleDiameter = 40.0;

  // Your existing tasksByDay data
  Map<int, List<Map<String, dynamic>>> tasksByDay = {
    0: [
      {"id": "task_0_1", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_2", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_3", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_4", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_5", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_6", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_7", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_8", "title": "Grocery Shopping and more stuff to make it wrap", "done": false},
      {"id": "task_0_9", "title": "Morning Jog", "done": true},
    ],
    1: [{"id": "task_1_1", "title": "Team Meeting", "done": false},],
    2: [],
    3: [
      {"id": "task_3_1", "title": "Project Deadline", "done": false},
      {"id": "task_3_2", "title": "Pay Bills", "done": true},
    ],
    4: [],
    5: [
      {"id": "task_5_1", "title": "Gym Session", "done": false},
      {"id": "task_5_2", "title": "Read a Book", "done": false},
    ],
    6: [{"id": "task_6_1", "title": "Plan Weekend", "done": false},],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: weekDays.length, vsync: this, initialIndex: _todayIndex);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTab(int index) {
    bool isSelected = _tabController.index == index;
    bool isToday = index == _todayIndex;

    Color textColor;
    Color circleFillColor = Colors.transparent;
    List<BoxShadow>? shadows;

    if (isSelected) {
      textColor = Colors.black; // Or Colors.white if primaryColor is dark
      circleFillColor = ColorName.primaryColor.withOpacity(0.9);
      shadows = null;
    } else if (isToday) {
      textColor = ColorName.primaryColor;
      circleFillColor = Colors.transparent;
      shadows = [
        BoxShadow(
          color: ColorName.primaryColor.withOpacity(0.4),
          blurRadius: 8,
          spreadRadius: 0,
          offset: const Offset(0, 0),
        ),
      ];
    } else {
      textColor = Colors.grey.shade500; // Slightly darker grey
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
    // Determine overall theme brightness for adaptive colors
    final Brightness platformBrightness = MediaQuery.platformBrightnessOf(context);
    final bool isDarkMode = platformBrightness == Brightness.dark;

    // Define opacities for light mode
    const double lightModeIncompleteOpacity = 0.1;
    const double lightModeCompletedOpacity = 0.1;

    final Color defaultTextColor = isDarkMode ? Colors.white : Colors.white;
    final Color completedTextColor = isDarkMode ? Colors.white38 : Colors.white38;

    // Modified background colors
    final Color tileBackgroundColor = isDarkMode
        ? ColorName.primaryColor.withOpacity(0.1)
        : ColorName.primaryColor.withOpacity(lightModeIncompleteOpacity);

    final Color completedTileBackgroundColor = isDarkMode
        ? ColorName.primaryColor.withOpacity(0.1)
        : ColorName.primaryColor.withOpacity(lightModeCompletedOpacity);

    return SizedBox(
      height: widget.height,
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.transparent,
            indicator: const BoxDecoration(),
            labelPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            splashFactory: NoSplash.splashFactory,
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            tabs: List.generate(weekDays.length, (index) => _buildTab(index)),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: List.generate(weekDays.length, (dayIndex) {
                final tasks = tasksByDay[dayIndex] ?? [];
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final task = tasks.removeAt(oldIndex);
                      tasks.insert(newIndex, task);
                    });
                  },
                  proxyDecorator: (Widget child, int index, Animation<double> animation) {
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
                      // Use the dynamically defined background colors here
                      color: isDone ? completedTileBackgroundColor : tileBackgroundColor,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            tasks[idx]["done"] = !isDone;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ReorderableDragStartListener(
                                index: idx,
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 8.0, left: 4.0),
                                  child: Icon(Icons.drag_indicator, color: Colors.grey, size: 20),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text(
                                    task["title"],
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                      color: isDone ? completedTextColor : defaultTextColor,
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
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  value: isDone,
                                  onChanged: (value) {
                                    setState(() {
                                      tasks[idx]["done"] = value ?? false;
                                    });
                                  },
                                  activeColor: ColorName.primaryColor,
                                  checkColor: Colors.black,
                                  side: MaterialStateBorderSide.resolveWith(
                                        (states) {
                                      if (states.contains(MaterialState.selected)) {
                                        return BorderSide(width: 1.5, color: ColorName.primaryColor);
                                      }
                                      return BorderSide(width: 1.5, color: Colors.white54);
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
    );
  }
}
