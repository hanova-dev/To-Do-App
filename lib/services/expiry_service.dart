// lib/services/expiry_service.dart
import 'dart:async';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import 'notification_service.dart';

/// Handles automatic task expiry — both on-launch batch processing
/// and within-session timers.
class ExpiryService {
  static final ExpiryService _instance = ExpiryService._internal();
  factory ExpiryService() => _instance;
  ExpiryService._internal();

  final Map<String, Timer> _timers = {};

  // ── Launch batch-processing ───────────────────────────────────────────────

  /// Called once on app launch. Archives any tasks whose deadline has passed.
  /// Returns count of newly archived tasks.
  Future<int> processExpiredOnLaunch(TaskRepository repo) async {
    final count = await repo.batchArchiveExpired();
    return count;
  }

  // ── Within-session timers ─────────────────────────────────────────────────

  /// Schedules an in-memory timer to auto-archive [task] when its deadline
  /// arrives (for tasks due within the current app session).
  void scheduleSessionTimer(
    TaskModel task,
    TaskRepository repo,
    void Function(TaskModel) onExpired,
  ) {
    if (task.deadline == null) return;
    final now = DateTime.now();
    final remaining = task.deadline!.difference(now);
    if (remaining.isNegative || remaining.inSeconds == 0) return;

    _cancelTimer(task.id);

    _timers[task.id] = Timer(remaining, () async {
      await repo.archiveTask(task.id, reason: 'expired');
      await NotificationService().cancelTaskNotifications(task.notificationIds);
      onExpired(task);
      _timers.remove(task.id);
    });
  }

  /// Cancels the session timer for a task (e.g., when it's completed/deleted).
  void cancelTimer(String taskId) => _cancelTimer(taskId);

  void _cancelTimer(String id) {
    _timers[id]?.cancel();
    _timers.remove(id);
  }

  /// Reschedules all timers for a list of active tasks.
  void rescheduleAll(
    List<TaskModel> tasks,
    TaskRepository repo,
    void Function(TaskModel) onExpired,
  ) {
    // Clear all existing timers
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();

    // Reschedule for tasks with near deadlines (within 24 hours)
    final now = DateTime.now();
    for (final task in tasks) {
      if (task.deadline == null || task.isCompleted || task.isArchived) continue;
      final remaining = task.deadline!.difference(now);
      if (remaining.isNegative || remaining.inDays > 0) continue;
      scheduleSessionTimer(task, repo, onExpired);
    }
  }

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
