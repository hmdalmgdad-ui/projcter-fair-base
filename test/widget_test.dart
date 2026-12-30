// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management_firebase/core/theme/app_theme.dart';
import 'package:task_management_firebase/features/tasks/domain/entities/task.dart';

void main() {
  group('Task entity', () {
    test('copyWith updates only selected fields', () {
      final task = Task(
        id: '1',
        ownerId: 'user-1',
        title: 'عنوان قديم',
        description: 'وصف قديم',
        isCompleted: false,
        createdAt: DateTime(2026),
      );

      final updated = task.copyWith(
        title: 'عنوان جديد',
        isCompleted: true,
      );

      expect(updated.id, task.id);
      expect(updated.ownerId, task.ownerId);
      expect(updated.title, 'عنوان جديد');
      expect(updated.description, task.description);
      expect(updated.isCompleted, isTrue);
      expect(updated.createdAt, task.createdAt);
    });
  });

  testWidgets('AppTheme uses Material 3 and RTL-compatible widgets',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Text('مهامي'),
          ),
        ),
      ),
    );

    expect(find.text('مهامي'), findsOneWidget);
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.useMaterial3, isTrue);
  });
}
