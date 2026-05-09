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
  static const String noDateTasks = 'No Due Date';
  static const String noTasks = 'No tasks yet!';
  static const String noTasksHint = 'Tap the + button to add your first task.';
  static const String allDone = 'All done! 🎉';

  // Summary card
  static const String tasksCompleted = 'tasks completed';
  static const String of = 'of';

  // Add / Edit
  static const String addTask = 'New Task';
  static const String editTask = 'Edit Task';
  static const String titleLabel = 'Title *';
  static const String titleHint = 'What do you need to do?';
  static const String descriptionLabel = 'Description';
  static const String descriptionHint = 'Add details (optional)';
  static const String dueDate = 'Due Date';
  static const String dueTime = 'Due Time';
  static const String priority = 'Priority';
  static const String save = 'Save Task';
  static const String update = 'Update Task';
  static const String titleRequired = 'Title is required';
  static const String selectDate = 'Add date';
  static const String selectTime = 'Add time';
  static const String noDate = 'No date';
  static const String dateRequiredForTime =
      'A date is required when setting a time';
  static const String clearDate = 'Clear date';
  static const String clearTime = 'Clear time';

  // Priority labels
  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';

  // Snackbars
  static const String taskDeleted = 'Task deleted';
  static const String taskArchived = 'Task archived';
  static const String taskRestored = 'Task restored';
  static const String undo = 'Undo';
  static const String taskAdded = 'Task added!';
  static const String taskUpdated = 'Task updated!';

  // Archive
  static const String expiredArchive = 'Expired Archive';
  static const String archiveEmpty = 'No archived tasks';
  static const String archiveEmptyHint = 'Expired and manually archived tasks appear here.';
  static const String restore = 'Restore';
  static const String deletePermanently = 'Delete';
  static const String expiredLabel = 'Expired';
  static const String archivedManualLabel = 'Archived';

  // Countdown
  static const String dueSoon = 'Due soon';
  static const String hoursLeft = 'h left';
  static const String minutesLeft = 'min left';

  // Deadline passed
  static const String deadlinePassed = 'Deadline has passed';
  static const String deadlinePassedBody =
      'This task\'s deadline has passed. Would you like to update it or archive it?';
  static const String updateDeadline = 'Update Deadline';
  static const String archiveNow = 'Archive Now';

  // Settings
  static const String settings = 'Settings';
  static const String notifications = 'Notifications';
  static const String enableNotifications = 'Enable Notifications';
  static const String quietHours = 'Quiet Hours';
  static const String quietHoursStart = 'Quiet Start';
  static const String quietHoursEnd = 'Quiet End';
  static const String notificationStyle = 'Notification Style';
  static const String minimal = 'Minimal';
  static const String minimalHint = 'Only at due time';
  static const String full = 'Full';
  static const String fullHint = '1 day, 2h, 15 min + due time reminders';
}
