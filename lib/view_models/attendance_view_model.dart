import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../services/attendance_api_service.dart';

class AttendanceViewModel extends ChangeNotifier {
  final AttendanceApiService _apiService = AttendanceApiService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _message = '';
  String get message => _message;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> doCheckIn(int employeeId) async {
    _setLoading(true);
    final success = await _apiService.checkIn(employeeId);
    _message = success ? "Berhasil Absen Masuk!" : "Gagal Absen Masuk.";
    _setLoading(false);
    return success;
  }

  Future<bool> doCheckOut(int employeeId) async {
    _setLoading(true);
    final success = await _apiService.checkOut(employeeId);
    _message = success ? "Berhasil Absen Pulang!" : "Gagal Absen Pulang.";
    _setLoading(false);
    return success;
  }

  Future<bool> doSubmitAbsence(int employeeId, String date, String status, String note) async {
    _setLoading(true);
    final request = AttendanceRequest(
      employeeId: employeeId,
      date: date,
      status: status,
      note: note,
    );
    final success = await _apiService.submitAbsence(request);
    _message = success ? "Izin/Sakit berhasil dikirim!" : "Gagal mengirim izin.";
    _setLoading(false);
    return success;
  }
}