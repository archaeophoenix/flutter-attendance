import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../services/employee_api_service.dart';

class EmployeeViewModel extends ChangeNotifier {
  final EmployeeApiService _apiService = EmployeeApiService();
  
  List<Employee> _employees = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Employee> get employees => _employees;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Employee? get selectedEmployee => _employees.isNotEmpty ? _employees.first : null;

  // READ PROCESS
  Future<void> loadEmployees() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _employees = await _apiService.fetchEmployees();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE PROCESS
  Future<bool> saveEmployee(String code, String name, String email, String phone, String position, String status, DateTime joinDate) async {
    _isLoading = true;
    notifyListeners();

    final employee = Employee(
      id: null,
      code: code,
      name: name,
      email: email,
      phone: phone,
      position: position,
      status: status,
      joinDate: joinDate,
    );
    bool isSuccess = await _apiService.addEmployee(employee);

    if (isSuccess) await loadEmployees(); // Refresh data otomatis
    return isSuccess;
  }

  // UPDATE PROCESS
  Future<bool> editEmployee(int id, String code, String name, String email, String phone, String position, String status, DateTime joinDate) async {
    _isLoading = true;
    notifyListeners();

    final employee = Employee(
      id: id,
      code: code,
      name: name,
      email: email,
      phone: phone,
      position: position,
      status: status,
      joinDate: joinDate,
    );
    bool isSuccess = await _apiService.updateEmployee(employee);

    if (isSuccess) await loadEmployees(); // Refresh data otomatis
    return isSuccess;
  }

  // DELETE PROCESS
  Future<bool> removeEmployee(int id) async {
    bool isSuccess = await _apiService.deleteEmployee(id);
    if (isSuccess) {
      _employees.removeWhere((e) => e.id == id);
      notifyListeners();
    }
    return isSuccess;
  }
}