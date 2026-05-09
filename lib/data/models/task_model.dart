// lib/data/models/task_model.dart
import 'package:hive_flutter/hive_flutter.dart';

part 'task_model.g.dart';

/// Priority enum stored as int in Hive.
@HiveType(typeId: 1)
enum Priority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

/// Core task data model persisted in Hive.
@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  /// Optional due date. Null means "no due date".
  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
  Priority priority;

  @HiveField(5)
  bool isCompleted;

  @HiveField(6)
  DateTime createdAt;

  /// Optional due time — stored as minutes-since-midnight (0–1439).
  /// Null means "no specific time".
  @HiveField(7)
  int? dueTimeMinutes;

  /// True when the task has been archived (expired or manually archived).
  @HiveField(8)
  bool isArchived;

  /// Reason for archival — "expired" | "manual" | null
  @HiveField(9)
  String? archivedReason;

  /// Notification IDs scheduled for this task (to cancel on edit/complete).
  @HiveField(10)
  List<int> notificationIds;

  /// DateTime when this task was archived (for display in the archive).
  @HiveField(11)
  DateTime? archivedAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.priority = Priority.medium,
    this.isCompleted = false,
    required this.createdAt,
    this.dueTimeMinutes,
    this.isArchived = false,
    this.archivedReason,
    List<int>? notificationIds,
    this.archivedAt,
  }) : notificationIds = notificationIds ?? [];

  // ── Computed helpers ─────────────────────────────────────────────────────

  /// Whether this task has a specific time set.
  bool get hasDueTime => dueTimeMinutes != null;

  /// The full deadline DateTime (date + time combined), or null.
  DateTime? get deadline {
    if (dueDate == null) return null;
    if (dueTimeMinutes == null) {
      // Date-only: deadline is midnight of that date
      return DateTime(dueDate!.year, dueDate!.month, dueDate!.day, 23, 59, 59);
    }
    final hours = dueTimeMinutes! ~/ 60;
    final minutes = dueTimeMinutes! % 60;
    return DateTime(dueDate!.year, dueDate!.month, dueDate!.day, hours, minutes);
  }

  /// True if deadline has passed and task is not completed.
  bool get isExpired {
    if (isCompleted || isArchived) return false;
    final dl = deadline;
    if (dl == null) return false;
    return DateTime.now().isAfter(dl);
  }

  /// Returns a copy of this task with optional field overrides.
  TaskModel copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    bool clearDueDate = false,
    Priority? priority,
    bool? isCompleted,
    int? dueTimeMinutes,
    bool clearDueTime = false,
    bool? isArchived,
    String? archivedReason,
    List<int>? notificationIds,
    DateTime? archivedAt,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      dueTimeMinutes: clearDueTime ? null : (dueTimeMinutes ?? this.dueTimeMinutes),
      isArchived: isArchived ?? this.isArchived,
      archivedReason: archivedReason ?? this.archivedReason,
      notificationIds: notificationIds ?? this.notificationIds,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}
