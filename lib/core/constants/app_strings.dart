// lib/core/constants/app_strings.dart

/// All user-visible strings in one place for easy localisation later.
class AppStrings {
  AppStrings._();

  static const String appName = 'Daily Tasks';

  // Home
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String todayTasks = "Today's Tasks";
  static const String upcomingTasks = 'Upcoming';
  static const String overdueTasks = 'Overdue';
  static const String noTasks = 'No tasks yet!';
  static const String noTasksHint = 'Tap the + button to add your first task.';
  static const String allDone = 'All done! 🎉';

  // Summary card
  static const String tasksCompleted = 'tasks completed';
  static const String of = 'of';

  // Add / Edit
  static const String addTask = 'Add Task';
  static const String editTask = 'Edit Task';
  static const String titleLabel = 'Title *';
  static const String titleHint = 'What do you need to do?';
  static const String descriptionLabel = 'Description';
  static const String descriptionHint = 'Add details (optional)';
  static const String dueDate = 'Due Date';
  static const String priority = 'Priority';
  static const String save = 'Save Task';
  static const String update = 'Update Task';
  static const String titleRequired = 'Title is required';
  static const String selectDate = 'Select date';

  // Priority labels
  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';

  // Snackbars
  static const String taskDeleted = 'Task deleted';
  static const String undo = 'Undo';
  static const String taskAdded = 'Task added!';
  static const String taskUpdated = 'Task updated!';
}
