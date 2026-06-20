import 'package:intl/intl.dart';

class Holiday {
  final int? id;
  final String name;
  final DateTime date;

  Holiday({
    this.id,
    required this.name,
    required this.date,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) {
    return Holiday(
      id: json['id'],
      name: json['name'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'date': DateFormat('yyyy-MM-dd').format(date),
    };
  }
}