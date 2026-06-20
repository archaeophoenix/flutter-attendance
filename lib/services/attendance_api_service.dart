import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/attendance_model.dart';

class AttendanceApiService {

  final String baseUrl = "http://0.0.0.0:8085/api/attendance"; 

  Future<bool> checkIn(int employeeId) async {
    final url = Uri.parse('$baseUrl/check-in');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"employee_id": employeeId}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> checkOut(int employeeId) async {
    final url = Uri.parse('$baseUrl/check-out');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"employee_id": employeeId}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> submitAbsence(AttendanceRequest request) async {
    final url = Uri.parse('$baseUrl/absence');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(request.toJsonAbsence()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}