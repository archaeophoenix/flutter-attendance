import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/report_api_service.dart';

class ReportViewModel extends ChangeNotifier {
  final ReportApiService _apiService = ReportApiService();

  ReportResponse? _reportData;
  bool _isLoading = false;
  String _errorMessage = '';

  ReportResponse? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> getReports({required String month, int? employeeId}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _reportData = await _apiService.fetchReports(month: month, employeeId: employeeId);
    } catch (e) {
      _errorMessage = e.toString().replaceAll("Exception: ", "");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}