// Main entry point for Task Manager application
import 'dart:io';
import 'package:task_manager/task.dart';

final String tasksFileName = 'tasks.json';

void main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  print('Type a number to choose an action.');

  final tasks = await loadTasks();

  while (true) {
    print('\n--- Task Manager Menu ---');
    print('1) List tasks');
    print('2) View task');
    print('3) Create task');
    print('4) Update task');
    print('5) Delete task');
    print('6) Mark complete');
    print('7) Save tasks');
    print('0) Exit');
    stdout.write('Choose an option: ');
    final input = stdin.readLineSync();
    switch (input) {
      case '1':
        listTasks(tasks);
        break;
      case '2':
        viewTask(tasks);
        break;
      case '3':
        createTask(tasks);
        break;
      case '4':
        updateTask(tasks);
        break;
      case '5':
        deleteTask(tasks);
        break;
      case '6':
        markComplete(tasks);
        break;
      case '7':
        await saveTasks(tasks);
        break;
      case '0':
        await saveTasks(tasks);
        print('Goodbye!');
        return;
      default:
        print('Invalid option.');
    }
  }
}

Future<List<Task>> loadTasks() async {
  final file = File(tasksFileName);
  if (!await file.exists()) {
    return <Task>[];
  }
  try {
    final contents = await file.readAsString();
    return Task.decodeList(contents);
  } catch (e) {
    print('Failed to load tasks: $e');
    return <Task>[];
  }
}

Future<void> saveTasks(List<Task> tasks) async {
  final file = File(tasksFileName);
  try {
    await file.writeAsString(Task.encodeList(tasks));
    print('Tasks saved to $tasksFileName');
  } catch (e) {
    print('Failed to save tasks: $e');
  }
}

void listTasks(List<Task> tasks) {
  if (tasks.isEmpty) {
    print('No tasks.');
    return;
  }
  for (var i = 0; i < tasks.length; i++) {
    final t = tasks[i];
    print('${i + 1}) [${t.isCompleted ? 'x' : ' '}] ${t.title} (id: ${t.id})');
  }
}

Task? _findByIndex(List<Task> tasks, String? input) {
  if (input == null) return null;
  final idx = int.tryParse(input);
  if (idx == null || idx < 1 || idx > tasks.length) return null;
  return tasks[idx - 1];
}

void viewTask(List<Task> tasks) {
  stdout.write('Enter task number to view: ');
  final input = stdin.readLineSync();
  final task = _findByIndex(tasks, input);
  if (task == null) {
    print('Task not found');
    return;
  }
  print('\n--- Task Details ---');
  print('ID: ${task.id}');
  print('Title: ${task.title}');
  print('Description: ${task.description}');
  print('Due: ${task.dueDate ?? 'No due date'}');
  print('Status: ${task.isCompleted ? 'Completed' : 'Pending'}');
}

void createTask(List<Task> tasks) {
  stdout.write('Title: ');
  final title = stdin.readLineSync() ?? '';
  stdout.write('Description (optional): ');
  final desc = stdin.readLineSync() ?? '';
  stdout.write('Due date (YYYY-MM-DD) optional: ');
  final dueInput = stdin.readLineSync();
  DateTime? due;
  if (dueInput != null && dueInput.isNotEmpty) {
    try {
      due = DateTime.parse(dueInput);
    } catch (_) {
      print('Invalid date format, ignoring due date.');
    }
  }
  final id = DateTime.now().millisecondsSinceEpoch.toString();
  final task = Task(id: id, title: title, description: desc, dueDate: due);
  tasks.add(task);
  print('Task created.');
}

void updateTask(List<Task> tasks) {
  stdout.write('Enter task number to update: ');
  final input = stdin.readLineSync();
  final task = _findByIndex(tasks, input);
  if (task == null) {
    print('Task not found');
    return;
  }
  stdout.write('New title (leave blank to keep): ');
  final title = stdin.readLineSync();
  if (title != null && title.isNotEmpty) task.title = title;
  stdout.write('New description (leave blank to keep): ');
  final desc = stdin.readLineSync();
  if (desc != null && desc.isNotEmpty) task.description = desc;
  stdout.write('New due date (YYYY-MM-DD) leave blank to keep, - to clear: ');
  final dueInput = stdin.readLineSync();
  if (dueInput != null) {
    if (dueInput == '-') {
      task.dueDate = null;
    } else if (dueInput.isNotEmpty) {
      try {
        task.dueDate = DateTime.parse(dueInput);
      } catch (_) {
        print('Invalid date format, keeping previous value.');
      }
    }
  }
  print('Task updated.');
}

void deleteTask(List<Task> tasks) {
  stdout.write('Enter task number to delete: ');
  final input = stdin.readLineSync();
  final task = _findByIndex(tasks, input);
  if (task == null) {
    print('Task not found');
    return;
  }
  tasks.remove(task);
  print('Task deleted.');
}

void markComplete(List<Task> tasks) {
  stdout.write('Enter task number to mark complete: ');
  final input = stdin.readLineSync();
  final task = _findByIndex(tasks, input);
  if (task == null) {
    print('Task not found');
    return;
  }
  task.complete();
  print('Task marked as completed.');
}
