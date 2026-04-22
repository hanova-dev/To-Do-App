// lib/data/repositories/task_repository.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

/// Abstracts all Hive CRUD operations for tasks.
/// Future phases can swap this with a remote repository.
class TaskRepository {
  static const String _boxName = 'tasks';

  Box<TaskModel> get _box => Hive.box<TaskModel>(_boxName);

  /// Opens the Hive box (call once at app start).
  static Future<void> init() async {
    await Hive.openBox<TaskModel>(_boxName);
  }

  /// Returns all tasks sorted by dueDate ascending.
  List<TaskModel> getAllTasks() {
    final tasks = _box.values.toList();
    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return tasks;
  }

  /// Adds a new task to the box.
  Future<void> addTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  /// Updates an existing task in-place.
  Future<void> updateTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  /// Deletes a task by its id.
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  /// Toggles the completion status of a task.
  Future<void> toggleComplete(String id) async {
    final task = _box.get(id);
    if (task != null) {
      task.isCompleted = !task.isCompleted;
      await task.save();
    }
  }
}
