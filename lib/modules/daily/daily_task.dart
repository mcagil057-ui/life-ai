enum TaskPriority { low, normal, high }

class DailyTask {
  const DailyTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;

  DailyTask copyWith({
    String? title,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    return DailyTask(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'priority': priority.name,
        'isCompleted': isCompleted,
      };

  factory DailyTask.fromJson(Map<String, Object?> json) {
    final priorityName = json['priority'] as String?;
    final priority = TaskPriority.values.firstWhere(
      (value) => value.name == priorityName,
      orElse: () => TaskPriority.normal,
    );
    return DailyTask(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      priority: priority,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
