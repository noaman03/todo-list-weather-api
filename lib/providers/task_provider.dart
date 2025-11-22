import 'package:flutter/foundation.dart';
import '../models/task.dart' show Task;
import '../services/database_helper.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> get categories => _categories;

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();

  Future<void> loadTasks() async {
    _tasks = await _databaseHelper.getTasks();
    _categories = await _databaseHelper.getCategories();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    int id = await _databaseHelper.insertTask(task);
    task.id = id;
    _tasks.add(task);

    if (task.dueDate != null) {
      await _notificationService.scheduleTaskNotification(task);
    }

    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _databaseHelper.updateTask(task);

    int index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }

    if (task.dueDate != null) {
      await _notificationService.scheduleTaskNotification(task);
    } else {
      await _notificationService.cancelNotification(task.id!);
    }

    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    await _databaseHelper.deleteTask(id);
    _tasks.removeWhere((task) => task.id == id);
    await _notificationService.cancelNotification(id);
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(Task task) async {
    task.isCompleted = !task.isCompleted;

    // If task is being marked as completed, record the completion time
    if (task.isCompleted) {
      task.completedAt = DateTime.now();
    } else {
      task.completedAt = null; // Clear completion time if unchecked
    }

    await updateTask(task);

    // If task is completed, cancel its notification
    if (task.isCompleted && task.id != null) {
      await _notificationService.cancelNotification(task.id!);
    }
  }

  Future<void> addCategory(String name, int color) async {
    await _databaseHelper.insertCategory(name, color);
    _categories = await _databaseHelper.getCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String name) async {
    await _databaseHelper.deleteCategory(name);
    _categories = await _databaseHelper.getCategories();
    notifyListeners();
  }

  Future<List<Task>> searchTasks(String query) async {
    return await _databaseHelper.searchTasks(query);
  }

  Future<List<Task>> getTasksByCategory(String category) async {
    return await _databaseHelper.getTasksByCategory(category);
  }
}
