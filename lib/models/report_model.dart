class ReportResponse {
  final String type;
  final String month;
  final int totalEmployees;
  final List<ReportData> data;

  ReportResponse({
    required this.type,
    required this.month,
    required this.totalEmployees,
    required this.data,
  });

  factory ReportResponse.fromJson(Map<String, dynamic> json) {
    return ReportResponse(
      type: json['type'] ?? '',
      month: json['month'] ?? '',
      totalEmployees: json['total_employees'] ?? 0,
      data: (json['data'] as List? ?? [])
          .map((item) => ReportData.fromJson(item))
          .toList(),
    );
  }
}

class ReportData {
  final int id;
  final String code;
  final String name;
  final String position;
  final String present;
  final String sick;
  final String leave;
  final String permission;
  final String absent;

  ReportData({
    required this.id,
    required this.code,
    required this.name,
    required this.position,
    required this.present,
    required this.sick,
    required this.leave,
    required this.permission,
    required this.absent,
  });

  factory ReportData.fromJson(Map<String, dynamic> json) {
    return ReportData(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      present: json['present']?.toString() ?? '0',
      sick: json['sick']?.toString() ?? '0',
      leave: json['leave']?.toString() ?? '0',
      permission: json['permission']?.toString() ?? '0',
      absent: json['absent']?.toString() ?? '0',
    );
  }
}