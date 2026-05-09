// lib/providers/task_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import '../services/notification_service.dart';
import '../services/expiry_service.dart';
import 'settings_provider.dart';

// Singleton repository instance provider
final taskRepositoryProvider = Provider<TaskRepository>((_) => TaskRepository());

/// Riverpod Notifier that manages the full list of active tasks.
class TaskNotifier extends Notifier<List<TaskModel>> {
  late TaskRepository _repo;

  @override
  List<TaskModel> build() {
    _repo = ref.read(taskRepositoryProvider);
    final tasks = _repo.getAllTasks();

    // On init, kick off session timers for tasks due within 24h
    _scheduleSessionTimers(tasks);

    return tasks;
  }

  void _refresh() {
    state = _repo.getAllTasks();
  }

  void _scheduleSessionTimers(List<TaskModel> tasks) {
    ExpiryService().rescheduleAll(tasks, _repo, (expired) {
      // Callback: task was auto-archived during this session
      _refresh();
    });
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  /// Add a brand-new task.
  Future<void> addTask({
    required String title,
    String? description,
    DateTime? dueDate,
    int? dueTimeMinutes,
    Priority priority = Priority.medium,
  }) async {
    final task = TaskModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      dueTimeMinutes: dueTimeMinutes,
      priority: priority,
      createdAt: DateTime.now(),
    );
    await _repo.addTask(task);

    // Schedule notifications
    final settings = ref.read(settingsProvider);
    final ids = await NotificationService().scheduleTaskNotifications(task, settings);
    if (ids.isNotEmpty) {
      await _repo.updateNotificationIds(task.id, ids);
    }

    // Schedule session timer if due within 24h
    ExpiryService().scheduleSessionTimer(task, _repo, (_) => _refresh());

    _refresh();
  }

  /// Update an existing task.
  Future<void> updateTask(TaskModel task) async {
    // Cancel old notifications before rescheduling
    await NotificationService().cancelTaskNotifications(task.notificationIds);

    // Check if past deadline and prompt (handled in UI layer)
    await _repo.updateTask(task);

    // Reschedule notifications with new deadline
    final settings = ref.read(settingsProvider);
    final ids = await NotificationService().scheduleTaskNotifications(task, settings);
    await _repo.updateNotificationIds(task.id, ids);

    // Reschedule session timer
    ExpiryService().cancelTimer(task.id);
    ExpiryService().scheduleSessionTimer(task, _repo, (_) => _refresh());

    _refresh();
  }

  /// Toggle complete/incomplete.
  Future<void> toggleComplete(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    // Cancel notifications when completed
    if (!task.isCompleted) {
      await NotificationService().cancelTaskNotifications(task.notificationIds);
      ExpiryService().cancelTimer(id);
    }
    await _repo.toggleComplete(id);
    _refresh();
  }

  /// Delete a task by id (permanent).
  Future<void> deleteTask(String id) async {
    final task = state.firstWhereOrNull((t) => t.id == id);
    if (task != null) {
      await NotificationService().cancelTaskNotifications(task.notificationIds);
    }
    ExpiryService().cancelTimer(id);
    await _repo.deleteTask(id);
    _refresh();
  }

  /// Archive a task manually.
  Future<void> archiveTask(String id) async {
    final task = state.firstWhereOrNull((t) => t.id == id);
    if (task != null) {
      await NotificationService().cancelTaskNotifications(task.notificationIds);
    }
    ExpiryService().cancelTimer(id);
    await _repo.archiveTask(id, reason: 'manual');
    _refresh();
  }

  /// Re-insert a previously deleted task (for undo).
  Future<void> restoreTask(TaskModel task) async {
    final restored = task.copyWith(
      isArchived: false,
      archivedReason: null,
      notificationIds: [],
    );
    await _repo.addTask(restored);

    // Reschedule notifications for restored task
    final settings = ref.read(settingsProvider);
    final ids = await NotificationService()
        .scheduleTaskNotifications(restored, settings);
    if (ids.isNotEmpty) {
      await _repo.updateNotificationIds(restored.id, ids);
    }

    _refresh();
  }

  // ── Archived tasks ────────────────────────────────────────────────────────

  List<TaskModel> get archivedTasks => _repo.getArchivedTasks();

  Future<void> restoreFromArchive(String id) async {
    await _repo.restoreFromArchive(id);
    _refresh();
  }

  Future<void> permanentlyDelete(String id) async {
    await _repo.deleteTask(id);
    _refresh();
  }

  // ── Computed getters ──────────────────────────────────────────────────────

  /// ALL today's tasks including completed (for progress summary card).
  List<TaskModel> get allTodayTasks {
    final now = DateTime.now();
    return state.where((t) {
      if (t.dueDate == null) return false;
      return t.dueDate!.year == now.year &&
          t.dueDate!.month == now.month &&
          t.dueDate!.day == now.day;
    }).toList();
  }

  /// Today's incomplete tasks (shown in Today section).
  List<TaskModel> get todayTasks {
    final now = DateTime.now();
    return state.where((t) {
      if (t.dueDate == null || t.isCompleted) return false;
      return t.dueDate!.year == now.year &&
          t.dueDate!.month == now.month &&
          t.dueDate!.day == now.day;
    }).toList();
  }

  /// Tasks overdue (past deadline, not completed).
  List<TaskModel> get overdueTasks {
    final now = DateTime.now();
    return state.where((t) {
      if (t.dueDate == null || t.isCompleted) return false;
      final deadline = t.deadline;
      if (deadline == null) return false;
      // Compare day-wise if no time, otherwise compare exact
      if (!t.hasDueTime) {
        final today = DateTime(now.year, now.month, now.day);
        final dDay = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
        return dDay.isBefore(today);
      } else {
        return deadline.isBefore(now);
      }
    }).toList();
  }

  /// Tasks with no due date (all, including completed).
  List<TaskModel> get undatedTasks =>
      state.where((t) => t.dueDate == null).toList();

  /// Tasks due after today (upcoming, not completed).
  List<TaskModel> get upcomingTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return state.where((t) {
      if (t.dueDate == null || t.isCompleted) return false;
      final dDay = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
      return dDay.isAfter(today);
    }).toList();
  }

  /// Tasks due within the next 24 hours (for countdown badge).
  List<TaskModel> get dueSoonTasks {
    final now = DateTime.now();
    final in24h = now.add(const Duration(hours: 24));
    return state.where((t) {
      if (t.dueDate == null || t.isCompleted) return false;
      final dl = t.deadline;
      if (dl == null) return false;
      return dl.isAfter(now) && dl.isBefore(in24h);
    }).toList();
  }

  int get completedTodayCount =>
      state.where((t) => t.isCompleted && _isToday(t.createdAt)).length;

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }
}

/// The main provider used by all screens.
final taskProvider =
    NotifierProvider<TaskNotifier, List<TaskModel>>(TaskNotifier.new);

// Extension helper
extension _ListExt<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
