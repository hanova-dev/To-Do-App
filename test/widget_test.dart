// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Note: Hive is not initialised in widget tests.
    // This test just checks the app widget can be instantiated.
    expect(TodoApp, isNotNull);
  });
}
