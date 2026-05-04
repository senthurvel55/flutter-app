class Project {
  final int id;
  final String name;
  final String description;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final String clientName;

  // Optional / future-ready
  final int taskCount;
  final int bugCount;
  final List<Member> members;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    this.startDate,
    this.endDate,
    required this.clientName,
    this.taskCount = 0,
    this.bugCount = 0,
    this.members = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      status: json['statusLabel'] ?? '',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : null,
      clientName: json['clientName'] ?? '',
      taskCount: json['taskCount'] ?? 0,
      bugCount: json['bugCount'] ?? 0,
      members: (json['members'] as List? ?? [])
          .map((e) => Member.fromJson(e))
          .toList(),
    );
  }
}
class Member {
  final int id;
  final String name;
  final String initials;

  Member({
    required this.id,
    required this.name,
    required this.initials,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      name: json['name'] ?? '',
      initials: json['initials'] ?? '',
    );
  }
}

