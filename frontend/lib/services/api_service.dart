import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../models/student.dart';
import '../models/attendance.dart';

class ApiService {
  /// ✅ Automatically detect correct base URL
  static String get baseUrl {
    if (kIsWeb) {
      // Flutter Web
      return 'http://localhost:3000/api';
    } else {
      // Android Emulator
      return 'http://10.0.2.2:3000/api';

      // 👉 Physical device example
      // return 'http://192.168.1.100:3000/api';
    }
  }

  // ================== TEST CONNECTION ==================
  Future<bool> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ================== AUTH ==================
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception(
        'Cannot connect to server at $baseUrl\n\n'
        '1. Backend running on port 3000\n'
        '2. Correct IP for emulator/device\n'
        '3. CORS enabled for web\n\n$e',
      );
    }
  }

  // ================== STUDENTS ==================
  Future<List<Student>> getStudents() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/students'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        if (response.body.isEmpty) return [];

        final List data = jsonDecode(response.body);
        return data.map((e) => Student.fromJson(e)).toList();
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception(
        'Failed to load students.\n'
        'Check backend & network.\n\n$e',
      );
    }
  }

  Future<Student> getStudent(String id) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/students/$id'));

      if (response.statusCode == 200) {
        return Student.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Student not found');
      }
    } catch (e) {
      throw Exception('Error fetching student: $e');
    }
  }

  Future<Student> createStudent(Student student) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/students'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );

      if (response.statusCode == 201) {
        return Student.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception('Error creating student: $e');
    }
  }

  Future<void> updateStudent(String id, Student student) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/students/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception('Error updating student: $e');
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/students/$id'));

      if (response.statusCode != 200) {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception('Error deleting student: $e');
    }
  }

  // ================== ATTENDANCE ==================
  Future<Attendance> markAttendance(Attendance attendance) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(attendance.toJson()),
      );

      if (response.statusCode == 201) {
        return Attendance.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception('Error marking attendance: $e');
    }
  }

  Future<void> markBulkAttendance(
      String date, List<Map<String, dynamic>> records) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/bulk'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'date': date,
          'records': records,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception('Error marking bulk attendance: $e');
    }
  }

  Future<List<Attendance>> getAttendance({
    String? date,
    String? studentId,
  }) async {
    try {
      String url = '$baseUrl/attendance?';
      if (date != null) url += 'date=$date&';
      if (studentId != null) url += 'student_id=$studentId&';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Attendance.fromJson(e)).toList();
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception(
        'Failed to load attendance.\n'
        'Check backend & connection.\n\n$e',
      );
    }
  }

  Future<AttendanceStats> getAttendanceStats({
    String? studentId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      String url = '$baseUrl/attendance/stats?';
      if (studentId != null) url += 'student_id=$studentId&';
      if (startDate != null) url += 'start_date=$startDate&';
      if (endDate != null) url += 'end_date=$endDate&';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return AttendanceStats.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load stats');
      }
    } catch (e) {
      throw Exception('Error fetching stats: $e');
    }
  }
}


