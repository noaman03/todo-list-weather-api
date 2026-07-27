import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:todo_weather_app/screens/calendar_view_screen.dart';
import 'package:todo_weather_app/theme/app_theme.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import 'add_edit_task_screen.dart';
import '../widgets/weather_widget.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get theme provider through context to properly observe changes
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List and Weather'),
        actions: [
          // Calendar button
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              // Navigate to calendar view
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CalendarViewScreen(),
                ),
              );
            },
            tooltip: 'Calendar View',
          ),

          // Theme toggle button
          IconButton(
            icon: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () {
              // Toggle theme
              themeProvider.toggleTheme();
            },
            tooltip: 'Toggle Theme',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor:
              ThemeProvider().themeMode == ThemeMode.dark
                  ? Colors.blue
                  : Colors.white,
          labelColor:
              ThemeProvider().themeMode == ThemeMode.dark
                  ? Colors.blue
                  : Colors.white,
          tabs: const [Tab(text: 'Active'), Tab(text: 'Completed')],
        ),
      ),
      body: Column(
        children: [
          const WeatherWidget(), // Add this
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTaskList(false), // Active tasks
                _buildTaskList(true), // Completed tasks
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(bool showCompleted) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        // Filter tasks based on completion status
        final filteredTasks =
            taskProvider.tasks
                .where((task) => task.isCompleted == showCompleted)
                .toList();

        if (filteredTasks.isEmpty) {
          return Center(
            child: Text(
              showCompleted ? 'No completed tasks' : 'No pending tasks',
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredTasks.length,
          itemBuilder: (context, index) {
            Task task = filteredTasks[index];

            // Check if task was completed after due date
            bool completedAfterDueDate =
                showCompleted &&
                task.dueDate != null &&
                task.completedAt != null &&
                task.completedAt!.isAfter(task.dueDate!);

            return Dismissible(
              key: Key(task.id.toString()),
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              direction: DismissDirection.endToStart,
              confirmDismiss: (direction) async {
                // Show confirmation dialog
                return await showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Delete Task'),
                      content: Text(
                        'Are you sure you want to delete "${task.title}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Delete'),
                        ),
                      ],
                    );
                  },
                );
              },
              onDismissed: (direction) {
                // Delete the task
                taskProvider.deleteTask(task.id!);

                // Show a snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Task "${task.title}" deleted'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () {
                        // Add the task back
                        taskProvider.addTask(task);
                      },
                    ),
                  ),
                );
              },
              child: Card(
                color:
                    completedAfterDueDate
                        ? Colors
                            .red
                            .shade100 // Red background for tasks completed after due date
                        : null,
                child: ListTile(
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (value) {
                      taskProvider.toggleTaskCompletion(task);
                    },
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                      color: completedAfterDueDate ? Colors.red : null,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.description.isNotEmpty)
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (task.dueDate != null)
                        Text(
                          'Due: ${DateFormat('MMM d, y - h:mm a').format(task.dueDate!)}',
                          style: TextStyle(
                            color:
                                completedAfterDueDate
                                    ? Colors.red
                                    : (!task.isCompleted &&
                                        task.dueDate!.isBefore(DateTime.now()))
                                    ? Colors.red
                                    : Colors.green,
                          ),
                        ),
                      if (completedAfterDueDate)
                        const Text(
                          'Completed late',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => AddEditTaskScreen(task: task),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          // Show confirmation dialog
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Delete Task'),
                                content: Text(
                                  'Are you sure you want to delete "${task.title}"?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      taskProvider.deleteTask(task.id!);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Task deleted')),
                                      );
                                    },
                                    child: const Text('Delete'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
