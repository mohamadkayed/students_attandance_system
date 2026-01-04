class Student {
  final int? id;
  final String studentId;
  final String name;
  final String? email;
  final String? course;
  final String? createdAt;

  Student({
    this.id,
    required this.studentId,
    required this.name,
    this.email,
    this.course,
    this.createdAt,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      studentId: json['student_id'] ?? json['studentId'] ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      course: json['course'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'name': name,
      'email': email,
      'course': course,
    };
  }
}

