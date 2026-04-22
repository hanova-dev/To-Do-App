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

  @HiveField(3)
  DateTime dueDate;

  @HiveField(4)
  Priority priority;

  @HiveField(5)
  bool isCompleted;

  @HiveField(6)
  DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    this.priority = Priority.medium,
    this.isCompleted = false,
    required this.createdAt,
  });

  /// Returns a copy of this task with optional field overrides.
  TaskModel copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    Priority? priority,
    bool? isCompleted,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}
