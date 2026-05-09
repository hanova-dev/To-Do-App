# Daily Tasks — Flutter To-Do App 

A clean, offline-first daily task manager built with Flutter.
[![Download APK](https://img.shields.io/badge/Download-APK-brightgreen?style=for-the-badge&logo=android)](https://github.com/hanova-dev/To-Do-App/releases/latest)
---

## ✨ Features

- ✅ **Full CRUD** — Create, Read, Update, Delete tasks
- 📅 **Grouped task list** — Today / Upcoming / Overdue sections
- 🎯 **Priority levels** — Low, Medium, High (colour-coded)
- 💾 **Offline persistence** — Hive local database (survives app restarts)
- 👆 **Swipe-to-delete** — with SnackBar Undo option
- ☑️ **Animated checkbox** — toggle complete / incomplete
- 📊 **Summary card** — progress bar for today's tasks
- 🪄 **Empty state** — friendly illustration when no tasks exist

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/     # AppColors, AppSizes, AppStrings
│   ├── theme/         # AppTheme (Material 3)
│   └── utils/         # Date helpers
├── data/
│   ├── models/        # TaskModel (Hive) + generated TypeAdapter
│   └── repositories/  # TaskRepository (Hive CRUD abstraction)
├── providers/         # TaskNotifier (Riverpod)
├── features/
│   ├── home/          # HomeScreen + SummaryCard + TaskTile
│   └── task_form/     # AddEditTaskScreen
├── shared/
│   └── widgets/       # EmptyState
└── main.dart
```

---

## 🛠️ Tech Stack

| Layer         | Technology              |
|---------------|-------------------------|
| Framework     | Flutter 3.41 (Stable)   |
| Language      | Dart 3.11               |
| State Mgmt    | Riverpod 2.x            |
| Local Storage | Hive + hive_flutter      |
| UI            | Material 3 + Google Fonts (Inter) |
| Swipe Delete  | flutter_slidable         |

---

## 🤔 Why Hive over SQLite?

- **No schema/migrations** — Hive's `TypeAdapter` codegen handles serialisation automatically
- **Faster reads** on mobile for flat object lists (no SQL joins needed for Phase 1)
- **Simple API** — `box.put(id, obj)` vs raw SQL strings
- Future phases can swap only the `TaskRepository` layer for a REST or SQLite backend without touching UI code

## 🤔 Why Riverpod over Provider/GetX?

- **Compile-time safe** — no runtime `NotFoundException` from missing providers
- `NotifierProvider` handles async Hive I/O cleanly
- Providers are pure Dart → unit-testable without Flutter widgets
- Scales naturally: swap repository in Phase 2, zero UI changes needed

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.x (`flutter --version`)
- Android Studio / VS Code with Flutter plugin

### Setup

```bash
# 1. Clone / open the project
cd "to do app"

# 2. Install dependencies
flutter pub get

# 3. Generate Hive TypeAdapters (already done — only needed after model changes)
dart run build_runner build --delete-conflicting-outputs

# 4. Run on a device/emulator
flutter run
```

---

## 📁 Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry — Hive init, ProviderScope, MaterialApp |
| `lib/data/models/task_model.dart` | Hive object model + Priority enum |
| `lib/data/repositories/task_repository.dart` | CRUD wrapper over Hive box |
| `lib/providers/task_provider.dart` | Riverpod state — addTask, updateTask, deleteTask, toggleComplete, restoreTask |
| `lib/features/home/home_screen.dart` | Main screen with grouped list and FAB |
| `lib/features/task_form/add_edit_task_screen.dart` | Create / Edit task form |
| `lib/core/theme/app_theme.dart` | Material 3 theme with Inter font |
| `lib/core/constants/` | AppColors, AppSizes, AppStrings — no magic numbers |
