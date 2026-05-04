class Attendance {
  final int attendanceId;
  final bool isCheckedIn;
  final bool isLateCheckIn;
  final String status;
  final int totalWorkMinutes;
  final String lastAction;
  final DateTime lastActionTime;
  final DateTime currentCheckInTime;

  Attendance({
    required this.attendanceId,
    required this.isCheckedIn,
    required this.isLateCheckIn,
    required this.status,
    required this.totalWorkMinutes,
    required this.lastAction,
    required this.lastActionTime,
    required this.currentCheckInTime,
  });

  // 🔹 Convert JSON → Object
  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      attendanceId: json['attendanceId'],
      isCheckedIn: json['isCheckedIn'],
      isLateCheckIn: json['isLateCheckIn'],
      status: json['status'],
      totalWorkMinutes: json['totalWorkMinutes'],
      lastAction: json['lastAction'],
      lastActionTime: DateTime.parse(json['lastActionTime']),
      currentCheckInTime: DateTime.parse(json['currentCheckInTime']),
    );
  }

  // 🔹 Convert Object → JSON (optional)
  Map<String, dynamic> toJson() {
    return {
      "attendanceId": attendanceId,
      "isCheckedIn": isCheckedIn,
      "isLateCheckIn": isLateCheckIn,
      "status": status,
      "totalWorkMinutes": totalWorkMinutes,
      "lastAction": lastAction,
      "lastActionTime": lastActionTime.toIso8601String(),
      "currentCheckInTime": currentCheckInTime.toIso8601String(),
    };
  }
}
