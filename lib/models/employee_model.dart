class Employee {
  final int? id;
  final String? code;
  final String name;
  final String email;
  final String phone;
  final String position;
  final String status;
  final DateTime joinDate;

  Employee({
    this.id,
    this.code,
    required this.name,
    required this.email,
    required this.phone,
    required this.position,
    required this.status,
    required this.joinDate,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      position: json['position'] ?? '',
      status: json['status'] ?? '',
      joinDate: json['join_date'] != null 
          ? DateTime.parse(json['join_date']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      'name': name,
      'email': email,
      'phone': phone,
      'position': position,
      'status': status,
      'join_date': joinDate.toIso8601String().split('T')[0],
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Employee &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ email.hashCode;
}