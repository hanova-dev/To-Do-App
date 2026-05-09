// lib/data/repositories/task_repository.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

/// Abstracts all Hive CRUD operations for tasks.
class TaskRepository {
  static const String _boxName = 'tasks';

  Box<TaskModel> get _box => Hive.box<TaskModel>(_boxName);

  /// Opens the Hive box (call once at app start).
  static Future<void> init() async {
    await Hive.openBox<TaskModel>(_boxName);
  }

  // ── Active Tasks ─────────────────────────────────────────────────────────

  /// Returns all non-archived tasks sorted by dueDate ascending (nulls last).
  List<TaskModel> getAllTasks() {
    final tasks = _box.values.where((t) => !t.isArchived).toList();
    tasks.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return tasks;
  }

  // ── Archived Tasks ────────────────────────────────────────────────────────

  /// Returns all archived tasks sorted by archivedAt descending (newest first).
  List<TaskModel> getArchivedTasks() {
    final tasks = _box.values.where((t) => t.isArchived).toList();
    tasks.sort((a, b) {
      if (a.archivedAt == null && b.archivedAt == null) return 0;
      if (a.archivedAt == null) return 1;
      if (b.archivedAt == null) return -1;
      return b.archivedAt!.compareTo(a.archivedAt!);
    });
    return tasks;
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  /// Adds a new task to the box.
  Future<void> addTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  /// Updates an existing task in-place.
  Future<void> updateTask(TaskModel task) async {
    await _box.put(task.id, task);
  }

  /// Permanently deletes a task by its id.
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

  // ── Archive Operations ────────────────────────────────────────────────────

  /// Soft-archives a task (moves to expired archive, not hard deleted).
  Future<void> archiveTask(String id, {String reason = 'manual'}) async {
    final task = _box.get(id);
    if (task != null) {
      task.isArchived = true;
      task.archivedReason = reason;
      task.archivedAt = DateTime.now();
      await task.save();
    }
  }

  /// Restores an archived task back to the active list.
  Future<void> restoreFromArchive(String id) async {
    final task = _box.get(id);
    if (task != null) {
      task.isArchived = false;
      task.archivedReason = null;
      task.archivedAt = null;
      await task.save();
    }
  }

  /// Batch-archives all tasks whose deadline has passed.
  /// Returns the number of tasks archived.
  Future<int> batchArchiveExpired() async {
    int count = 0;
    final now = DateTime.now();
    final active = _box.values.where((t) => !t.isArchived && !t.isCompleted);
    for (final task in active) {
      final dl = task.deadline;
      if (dl != null && now.isAfter(dl)) {
        task.isArchived = true;
        task.archivedReason = 'expired';
        task.archivedAt = now;
        await task.save();
        count++;
      }
    }
    return count;
  }

  /// Updates notification IDs stored on a task.
  Future<void> updateNotificationIds(String id, List<int> ids) async {
    final task = _box.get(id);
    if (task != null) {
      task.notificationIds = ids;
      await task.save();
    }
  }
}
