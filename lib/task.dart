// Represents a single task in the task manager
import 'dart:convert';

class Task {
  // Non-nullable fields - must be initialized
  final String id;
  String title;
  String description;

  // Nullable field - can be null
  DateTime? dueDate;

  // Non-nullable with default value
  bool isCompleted;

  // Constructor with required and optional parameters
  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.isCompleted = false,
  });

  // Method to mark task as completed
  void complete() {
    isCompleted = true;
  }

  // Method to check if task is overdue
  bool isOverdue() {
    // Safe null checking with ?.
    final due = dueDate;
    if (due == null) {
      return false; // No due date means not overdue
    }
    return DateTime.now().isAfter(due);
  }

  // String representation for debugging
  @override
  String toString() {
    final status = isCompleted ? 'Completed' : 'Pending';
    final due = dueDate != null
        ? 'Due: ${dueDate!.toLocal().toString().split(' ')[0]}'
        : 'No due date';
    return 'Task: $title ($status) - $due';
  }

  // Convert Task to a Map for JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  // Create a Task from a Map (decoded JSON)
  factory Task.fromJson(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'] as String)
          : null,
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }

  // Convenience to encode list of tasks to JSON string
  static String encodeList(List<Task> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  // Convenience to decode list of tasks from JSON string
  static List<Task> decodeList(String source) {
    final List<dynamic> decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
