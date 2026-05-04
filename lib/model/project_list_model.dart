class ProjectListModel {
  final int id;
  final String type;
  final String title;
  final String sequenceNo;
  final String? description;
  final int inchargeId;
  final String inchargeName;
  final int clientId;
  final String clientName;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final int statusId;
  final String statusLabel;
  final String createdBy;
  final DateTime createdAt;
  final String updatedBy;
  final DateTime updatedAt;

  ProjectListModel({
    required this.id,
    required this.type,
    required this.title,
    required this.sequenceNo,
    this.description,
    required this.inchargeId,
    required this.inchargeName,
    required this.clientId,
    required this.clientName,
    this.startDate,
    this.endDate,
    required this.isActive,
    required this.statusId,
    required this.statusLabel,
    required this.createdBy,
    required this.createdAt,
    required this.updatedBy,
    required this.updatedAt,
  });

  factory ProjectListModel.fromJson(Map<String, dynamic> json) {
    return ProjectListModel(
      id: json['id'],
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      sequenceNo: json['sequence_no'] ?? '',
      description: json['description'],
      inchargeId: json['inchargeId'] ?? 0,
      inchargeName: json['inchargeName'] ?? '',
      clientId: json['clientId'] ?? 0,
      clientName: json['clientName'] ?? '',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : null,
      isActive: json['isActive'] == 1,
      statusId: json['statusId'] ?? 0,
      statusLabel: json['statusLabel'] ?? '',
      createdBy: json['createdBy'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedBy: json['updatedBy'] ?? '',
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'sequence_no': sequenceNo,
      'description': description,
      'inchargeId': inchargeId,
      'inchargeName': inchargeName,
      'clientId': clientId,
      'clientName': clientName,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isActive': isActive ? 1 : 0,
      'statusId': statusId,
      'statusLabel': statusLabel,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedBy': updatedBy,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
