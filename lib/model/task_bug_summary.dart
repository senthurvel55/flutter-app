class TaskBugSummary {
  final Task task;
  final Bug bug;

  TaskBugSummary({
    required this.task,
    required this.bug,
  });

  factory TaskBugSummary.fromJson(Map<String, dynamic> json) {
    return TaskBugSummary(
      task: Task.fromJson(json['task'] ?? {}),
      bug: Bug.fromJson(json['bug'] ?? {}),
    );
  }
}

/* ---------------- NESTED CLASSES ---------------- */

class Task {
  final int todo;
  final int inProgress;

  Task({
    required this.todo,
    required this.inProgress,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      todo: int.parse(json['todo'] ?? '0'),
      inProgress: int.parse(json['inProgress'] ?? '0'),
    );
  }
}

class Bug {
  final int todo;
  final int inProgress;
  final int reopened;
  final int resolved;

  Bug({
    required this.todo,
    required this.inProgress,
    required this.reopened,
    required this.resolved,
  });

  factory Bug.fromJson(Map<String, dynamic> json) {
    return Bug(
      todo: int.parse(json['todo'] ?? '0'),
      inProgress: int.parse(json['inProgress'] ?? '0'),
      reopened: int.parse(json['reopened'] ?? '0'),
      resolved: int.parse(json['resolved'] ?? '0'),
    );
  }
}
