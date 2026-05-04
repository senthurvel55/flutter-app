class HoursSummary {
  final String taskTotalHours;
  final String bugTotalHours;
  final String taskTotalHoursPerDay;
  final String bugTotalHoursPerDay;

  HoursSummary({
    required this.taskTotalHours,
    required this.bugTotalHours,
    required this.taskTotalHoursPerDay,
    required this.bugTotalHoursPerDay,
  });

  factory HoursSummary.fromJson(Map<String, dynamic> json) {
    return HoursSummary(
      taskTotalHours: json['taskTotalHours'] ?? '0h 00m',
      bugTotalHours: json['bugTotalHours'] ?? '0h 00m',
      taskTotalHoursPerDay: json['taskTotalHoursPerDay'] ?? '0h 00m',
      bugTotalHoursPerDay: json['bugTotalHoursPerDay'] ?? '0h 00m',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taskTotalHours': taskTotalHours,
      'bugTotalHours': bugTotalHours,
      'taskTotalHoursPerDay': taskTotalHoursPerDay,
      'bugTotalHoursPerDay': bugTotalHoursPerDay,
    };
  }
}
