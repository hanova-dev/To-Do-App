// lib/providers/task_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';

// Singleton repository instance provider
final taskRepositoryProvider = Provider<TaskRepository>((_) => TaskRepository());

/// Riverpod Notifier that manages the full list of tasks.
class TaskNotifier extends Notifier<List<TaskModel>> {
  late TaskRepository _repo;

  @override
  List<TaskModel> build() {
    _repo = ref.read(taskRepositoryProvider);
    return _repo.getAllTasks();
  }

  void _refresh() {
    state = _repo.getAllTasks();
  }

  /// Add a brand-new task.
  Future<void> addTask({
    required String title,
    String? description,
    required DateTime dueDate,
    Priority priority = Priority.medium,
  }) async {
    final task = TaskModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      createdAt: DateTime.now(),
    );
    await _repo.addTask(task);
    _refresh();
  }

  /// Update an existing task.
  Future<void> updateTask(TaskModel task) async {
    await _repo.updateTask(task);
    _refresh();
  }

  /// Toggle complete/incomplete.
  Future<void> toggleComplete(String id) async {
    await _repo.toggleComplete(id);
    _refresh();
  }

  /// Delete a task by id.
  Future<void> deleteTask(String id) async {
    await _repo.deleteTask(id);
    _refresh();
  }

  /// Re-insert a previously deleted task (for undo).
  Future<void> restoreTask(TaskModel task) async {
    await _repo.addTask(task);
    _refresh();
  }

  // ── Computed getters ─────────────────────────────────────────────────────

  /// Today's tasks (due date == today).
  List<TaskModel> get todayTasks {
    final now = DateTime.now();
    return state.where((t) {
      return t.dueDate.year == now.year &&
          t.dueDate.month == now.month &&
          t.dueDate.day == now.day;
    }).toList();
  }

  /// Tasks overdue (due date < today and not completed).
  List<TaskModel> get overdueTasks {
    final today = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return state.where((t) {
      final d =
          DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      return d.isBefore(today) && !t.isCompleted;
    }).toList();
  }

  /// Tasks due after today.
  List<TaskModel> get upcomingTasks {
    final today = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return state.where((t) {
      final d =
          DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      return d.isAfter(today);
    }).toList();
  }

  int get completedTodayCount =>
      todayTasks.where((t) => t.isCompleted).length;
}

/// The main provider used by all screens.
final taskProvider =
    NotifierProvider<TaskNotifier, List<TaskModel>>(TaskNotifier.new);
