import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/report_model.dart';

class ReportApiService {
  final String baseUrl = "http://0.0.0.0:8085/api/reports/monthly/";

  Future<ReportResponse> fetchReports({required String month, int? employeeId}) async {
    String url = "$baseUrl?month=$month";
    if (employeeId != null) {
      url += "&employee_id=$employeeId";
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ReportResponse.fromJson(data);
      } else {
        throw Exception("Gagal memuat data laporan");
      }
    } catch (e) {
      throw Exception("Terjadi kesalahan: $e");
    }
  }
}