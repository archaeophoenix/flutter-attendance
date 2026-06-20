class AttendanceRequest {
  final int employeeId;
  final String? date;
  final String? status;
  final String? note;

  AttendanceRequest({
    required this.employeeId,
    this.date,
    this.status,
    this.note,
  });

  Map<String, dynamic> toJsonCheckInOrOut() {
    return {
      "employee_id": employeeId,
    };
  }

  Map<String, dynamic> toJsonAbsence() {
    return {
      "employee_id": employeeId,
      "date": date,
      "status": status,
      "note": note,
    };
  }
}