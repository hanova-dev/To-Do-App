// lib/providers/settings_provider.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/notification_settings_model.dart';

const _kSettingsKey = 'notification_settings';

class SettingsNotifier extends Notifier<NotificationSettings> {
  @override
  NotificationSettings build() {
    _loadFromPrefs();
    return const NotificationSettings();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_kSettingsKey);
    if (json != null) {
      state = NotificationSettings.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSettingsKey, jsonEncode(state.toJson()));
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _save();
  }

  Future<void> setQuietStart(int hour, int minute) async {
    state = state.copyWith(quietStartHour: hour, quietStartMinute: minute);
    await _save();
  }

  Future<void> setQuietEnd(int hour, int minute) async {
    state = state.copyWith(quietEndHour: hour, quietEndMinute: minute);
    await _save();
  }

  Future<void> setStyle(NotificationStyle style) async {
    state = state.copyWith(style: style);
    await _save();
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, NotificationSettings>(
  SettingsNotifier.new,
);
