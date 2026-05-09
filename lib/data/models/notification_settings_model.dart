// lib/data/models/notification_settings_model.dart

/// Notification style preference.
enum NotificationStyle { minimal, full }

/// User notification preferences — persisted via SharedPreferences.
class NotificationSettings {
  final bool enabled;

  /// Quiet hours start — hour of day (0–23), default 22 (10 PM).
  final int quietStartHour;
  final int quietStartMinute;

  /// Quiet hours end — hour of day (0–23), default 8 (8 AM).
  final int quietEndHour;
  final int quietEndMinute;

  final NotificationStyle style;

  const NotificationSettings({
    this.enabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 0,
    this.quietEndHour = 8,
    this.quietEndMinute = 0,
    this.style = NotificationStyle.full,
  });

  /// Check if [now] is within the quiet window.
  bool isQuietHour(DateTime now) {
    final currentMinutes = now.hour * 60 + now.minute;
    final startMinutes = quietStartHour * 60 + quietStartMinute;
    final endMinutes = quietEndHour * 60 + quietEndMinute;

    if (startMinutes <= endMinutes) {
      // Same day window (e.g., 08:00–22:00)
      return currentMinutes >= startMinutes && currentMinutes < endMinutes;
    } else {
      // Overnight window (e.g., 22:00–08:00)
      return currentMinutes >= startMinutes || currentMinutes < endMinutes;
    }
  }

  NotificationSettings copyWith({
    bool? enabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    NotificationStyle? style,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      style: style ?? this.style,
    );
  }

  /// Convert to a Map for SharedPreferences persistence.
  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'quietStartHour': quietStartHour,
        'quietStartMinute': quietStartMinute,
        'quietEndHour': quietEndHour,
        'quietEndMinute': quietEndMinute,
        'style': style.index,
      };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] as bool? ?? true,
      quietStartHour: json['quietStartHour'] as int? ?? 22,
      quietStartMinute: json['quietStartMinute'] as int? ?? 0,
      quietEndHour: json['quietEndHour'] as int? ?? 8,
      quietEndMinute: json['quietEndMinute'] as int? ?? 0,
      style: NotificationStyle.values[json['style'] as int? ?? 1],
    );
  }
}
