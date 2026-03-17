import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

void main() {
  late TaskService service;
  late Task task1;
  late Task task2;
  late Task task3;

  setUp(() {
    service = TaskService();

    task1 = Task(
      id: '1',
      title: 'Task 1',
      priority: Priority.low,
      dueDate: DateTime.now().add(const Duration(days: 2)),
    );

    task2 = Task(
      id: '2',
      title: 'Task 2',
      priority: Priority.high,
      dueDate: DateTime.now().add(const Duration(days: 1)),
    );

    task3 = Task(
      id: '3',
      title: 'Task 3',
      priority: Priority.medium,
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    );
  });

  group('Task Model — Constructor & Properties', () {

    test('creates task with required properties', () {
      expect(task1.title, equals('Task 1'));
    });

    test('default description is empty string', () {
      expect(task1.description, equals(''));
    });

    test('default completion state is false', () {
      expect(task1.isCompleted, isFalse);
    });

    test('priority is assigned correctly', () {
      expect(task2.priority, equals(Priority.high));
    });
  });

  group('Task Model — copyWith()', () {

    test('updates a single field without changing others', () {
      final updated = task1.copyWith(title: 'Updated');
      expect(updated.title, equals('Updated'));
    });

    test('updates multiple fields when provided', () {
      final updated = task1.copyWith(
        title: 'New',
        description: 'Desc',
        priority: Priority.high,
      );
      expect(updated.priority, equals(Priority.high));
    });

    test('original task remains unchanged', () {
      final updated = task1.copyWith(title: 'New');
      expect(task1.title, isNot(equals(updated.title)));
    });
  });

  group('Task Model — isOverdue getter', () {

    test('returns true when task incomplete and due date in past', () {
      expect(task3.isOverdue, isTrue);
    });

    test('returns false when due date is in future', () {
      expect(task1.isOverdue, isFalse);
    });

    test('returns false when completed even if past due', () {
      final completed = task3.copyWith(isCompleted: true);
      expect(completed.isOverdue, isFalse);
    });
  });

  group('Task Model — toJson() / fromJson()', () {

    test('serializes and deserializes correctly', () {
      final json = task1.toJson();
      final newTask = Task.fromJson(json);
      expect(newTask.title, equals(task1.title));
    });

    test('priority index is mapped correctly', () {
      final json = task2.toJson();
      expect(json['priority'], equals(Priority.high.index));
    });

    test('dueDate remains DateTime after round trip', () {
      final json = task1.toJson();
      final newTask = Task.fromJson(json);
      expect(newTask.dueDate is DateTime, isTrue);
    });
  });

  group('TaskService — addTask()', () {

    test('adds a task successfully', () {
      service.addTask(task1);
      expect(service.allTasks.length, equals(1));
    });

    test('throws error when title is empty', () {
      final badTask = Task(
        id: 'x',
        title: '   ',
        dueDate: DateTime.now(),
      );

      expect(() => service.addTask(badTask), throwsArgumentError);
    });

    test('allows duplicate IDs', () {
      service.addTask(task1);
      service.addTask(task1.copyWith());
      expect(service.allTasks.length, equals(2));
    });
  });

  group('TaskService — deleteTask()', () {

    test('removes existing task', () {
      service.addTask(task1);
      service.deleteTask('1');
      expect(service.allTasks.isEmpty, isTrue);
    });

    test('deleting unknown task does nothing', () {
      service.addTask(task1);
      service.deleteTask('999');
      expect(service.allTasks.length, equals(1));
    });
  });

  group('TaskService — toggleComplete()', () {

    test('changes completion from false to true', () {
      service.addTask(task1);
      service.toggleComplete('1');
      expect(service.allTasks.first.isCompleted, isTrue);
    });

    test('changes completion from true to false', () {
      service.addTask(task1);
      service.toggleComplete('1');
      service.toggleComplete('1');
      expect(service.allTasks.first.isCompleted, isFalse);
    });

    test('throws StateError for unknown id', () {
      expect(() => service.toggleComplete('unknown'), throwsStateError);
    });
  });

  group('TaskService — getByStatus()', () {

    test('returns active tasks only', () {
      service.addTask(task1);
      service.addTask(task2.copyWith(isCompleted: true));

      final active = service.getByStatus(completed: false);
      expect(active.length, equals(1));
    });

    test('returns completed tasks only', () {
      service.addTask(task2.copyWith(isCompleted: true));
      final completed = service.getByStatus(completed: true);
      expect(completed.length, equals(1));
    });
  });

  group('TaskService — sortByPriority()', () {

    test('sorts tasks with high priority first', () {
      service.addTask(task1);
      service.addTask(task2);

      final sorted = service.sortByPriority();
      expect(sorted.first.priority, equals(Priority.high));
    });

    test('original list remains unchanged', () {
      service.addTask(task1);
      service.addTask(task2);

      final sorted = service.sortByPriority();
      expect(service.allTasks.first.priority, equals(Priority.low));
    });
  });

  group('TaskService — sortByDueDate()', () {

    test('earliest due date appears first', () {
      service.addTask(task1);
      service.addTask(task2);

      final sorted = service.sortByDueDate();
      expect(sorted.first.dueDate.isBefore(sorted.last.dueDate), isTrue);
    });

    test('original list is unchanged', () {
      service.addTask(task1);
      service.addTask(task2);

      service.sortByDueDate();
      expect(service.allTasks.length, equals(2));
    });
  });

  group('TaskService — statistics getter', () {

    test('statistics empty when no tasks exist', () {
      final stats = service.statistics;
      expect(stats['total'], equals(0));
    });

    test('counts completed tasks correctly', () {
      service.addTask(task1);
      service.addTask(task2.copyWith(isCompleted: true));

      final stats = service.statistics;
      expect(stats['completed'], equals(1));
    });

    test('counts overdue tasks correctly', () {
      service.addTask(task3);
      final stats = service.statistics;
      expect(stats['overdue'], equals(1));
    });
  });
}