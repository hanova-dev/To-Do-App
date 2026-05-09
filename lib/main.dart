// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/models/task_model.dart';
import 'data/repositories/task_repository.dart';
import 'features/home/home_screen.dart';
import 'services/expiry_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize timezone data
  tz.initializeTimeZones();

  // 2. Initialize Hive and register TypeAdapters
  await Hive.initFlutter();
  Hive.registerAdapter(PriorityAdapter());
  Hive.registerAdapter(TaskModelAdapter());

  // 3. Open the tasks box
  await TaskRepository.init();

  // 4. Initialize notification service
  await NotificationService().initialize();

  // 5. Batch-process any expired tasks from offline period
  final repo = TaskRepository();
  final expiredCount = await ExpiryService().processExpiredOnLaunch(repo);
  debugPrint('Archived $expiredCount expired tasks on launch');

  // 6. Launch app

  runApp(
    const ProviderScope(child: TodoApp()),
  );
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
