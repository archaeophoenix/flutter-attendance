import 'package:flutter/material.dart';
import '../models/holiday_model.dart';
import '../services/holiday_api_service.dart';

class HolidayViewModel extends ChangeNotifier {
  final HolidayApiService _apiService = HolidayApiService();

  List<Holiday> _holidays = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Holiday> get holidays => _holidays;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // READ PROCESS
  Future<void> loadHolidays() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _holidays = await _apiService.fetchHolidays();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE PROCESS
  Future<bool> saveHoliday(String name, DateTime date) async {
    _isLoading = true;
    notifyListeners();

    final holiday = Holiday(
      id: null,
      name: name,
      date: date,
    );
    bool isSuccess = await _apiService.addHoliday(holiday);

    if (isSuccess) await loadHolidays(); // Refresh data otomatis
    return isSuccess;
  }

  // UPDATE PROCESS
  Future<bool> editHoliday(int id, String name, DateTime date) async {
    _isLoading = true;
    notifyListeners();

    final holiday = Holiday(
      id: id,
      name: name,
      date: date,
    );
    bool isSuccess = await _apiService.updateHoliday(holiday);

    if (isSuccess) await loadHolidays(); // Refresh data otomatis
    return isSuccess;
  }

  // DELETE PROCESS
  Future<bool> deleteHoliday(int id) async {
    bool isSuccess = await _apiService.deleteHoliday(id);
    if (isSuccess) {
      _holidays.removeWhere((h) => h.id == id);
      notifyListeners();
    }
    return isSuccess;
  }
}