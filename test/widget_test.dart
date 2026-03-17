import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/widgets/task_tile.dart';

void main() {

  Widget createWidget(Task task,
      {VoidCallback? onToggle, VoidCallback? onDelete}) {
    return MaterialApp(
      home: Scaffold(
        body: TaskTile(
          task: task,
          onToggle: onToggle ?? () {},
          onDelete: onDelete ?? () {},
        ),
      ),
    );
  }

  final task = Task(
    id: '1',
    title: 'Test Task',
    priority: Priority.high,
    dueDate: DateTime.now(),
  );

  group('TaskTile — Rendering', () {

    testWidgets('displays task title', (tester) async {
      await tester.pumpWidget(createWidget(task));
      expect(find.text('Test Task'), findsOneWidget);
    });

    testWidgets('shows priority label', (tester) async {
      await tester.pumpWidget(createWidget(task));
      expect(find.text('HIGH'), findsOneWidget);
    });

    testWidgets('checkbox reflects completion state', (tester) async {
      await tester.pumpWidget(createWidget(task));
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isFalse);
    });

    testWidgets('delete icon is present', (tester) async {
      await tester.pumpWidget(createWidget(task));
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });
  });

  group('TaskTile — Checkbox Interaction', () {

    testWidgets('onToggle is called when checkbox tapped', (tester) async {
      bool called = false;

      await tester.pumpWidget(
        createWidget(task, onToggle: () => called = true),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('onToggle called exactly once', (tester) async {
      int count = 0;

      await tester.pumpWidget(
        createWidget(task, onToggle: () => count++),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      expect(count, equals(1));
    });
  });

  group('TaskTile — Delete Interaction', () {

    testWidgets('onDelete triggered on icon tap', (tester) async {
      bool called = false;

      await tester.pumpWidget(
        createWidget(task, onDelete: () => called = true),
      );

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('onDelete called exactly once', (tester) async {
      int count = 0;

      await tester.pumpWidget(
        createWidget(task, onDelete: () => count++),
      );

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();

      expect(count, equals(1));
    });
  });

  group('TaskTile — Completed State UI', () {

    testWidgets('shows lineThrough when task completed', (tester) async {
      final completedTask = task.copyWith(isCompleted: true);

      await tester.pumpWidget(createWidget(completedTask));

      final text = tester.widget<Text>(find.text('Test Task'));
      expect(text.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('no decoration when task active', (tester) async {
      await tester.pumpWidget(createWidget(task));

      final text = tester.widget<Text>(find.text('Test Task'));
      expect(text.style?.decoration, TextDecoration.none);
    });
  });

  group('TaskTile — Key Assertions', () {

    testWidgets('tile uses ValueKey with task id', (tester) async {
      await tester.pumpWidget(createWidget(task));
      expect(find.byKey(const ValueKey('1')), findsOneWidget);
    });

    testWidgets('checkbox and delete keys exist', (tester) async {
      await tester.pumpWidget(createWidget(task));

      expect(find.byKey(const Key('checkbox_1')), findsOneWidget);
      expect(find.byKey(const Key('delete_1')), findsOneWidget);
    });
  });
}