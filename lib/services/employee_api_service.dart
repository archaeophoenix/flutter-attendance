import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee_model.dart';

class EmployeeApiService {
  static const String baseUrl = 'http://0.0.0.0:8085/api/employees';

  // READ (Get All Employees)
  Future<List<Employee>> fetchEmployees() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List<dynamic> data = jsonResponse['data']; // Mengambil array di dalam key 'data'
        return data.map((item) => Employee.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat karyawan dari server.');
      }
    } catch (e) {
      rethrow;
    }
  }

  // CREATE (Add Employee)
  Future<bool> addEmployee(Employee employee) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(employee.toJson()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // UPDATE (Edit Employee)
  Future<bool> updateEmployee(Employee employee) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/${employee.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(employee.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // DELETE (Remove Employee)
  Future<bool> deleteEmployee(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}