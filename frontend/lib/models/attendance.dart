class Attendance {
  final int? id;
  final String studentId;
  final String date;
  final String status; // 'present', 'absent', 'late'
  final String? notes;
  final String? studentName;
  final String? course;
  final String? createdAt;

  Attendance({
    this.id,
    required this.studentId,
    required this.date,
    required this.status,
    this.notes,
    this.studentName,
    this.course,
    this.createdAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      studentId: json['student_id'] ?? json['studentId'],
      date: json['date'],
      status: json['status'],
      notes: json['notes'],
      studentName: json['student_name'],
      course: json['course'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'date': date,
      'status': status,
      'notes': notes,
    };
  }
}

class AttendanceStats {
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final double attendanceRate;

  AttendanceStats({
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.attendanceRate,
  });

  factory AttendanceStats.fromJson(Map<String, dynamic> json) {
    return AttendanceStats(
      totalDays: json['total_days'] ?? 0,
      presentDays: json['present_days'] ?? 0,
      absentDays: json['absent_days'] ?? 0,
      lateDays: json['late_days'] ?? 0,
      attendanceRate: (json['attendance_rate'] ?? 0).toDouble(),
    );
  }
}

