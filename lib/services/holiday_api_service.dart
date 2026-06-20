import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';

class HolidayApiService {

  static const String baseUrl = 'http://0.0.0.0:8085/api'; 

  Future<List<Holiday>> fetchHolidays() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/holidays'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List<dynamic> data = jsonResponse['data']; // Mengambil array di dalam key 'data'
        return data.map((item) => Holiday.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat libur: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  // CREATE (Add Holiday)
  Future<bool> addHoliday(Holiday holiday) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/holidays'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(holiday.toJson()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // UPDATE (Edit Holiday)
  Future<bool> updateHoliday(Holiday holiday) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/holidays/${holiday.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(holiday.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // DELETE (Remove Holiday)
  Future<bool> deleteHoliday(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/holidays/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}