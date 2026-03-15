import 'subject.dart';

class Semester {
  final int number;
  final String department;
  final String scheme;
  final List<Subject> subjects;

  Semester({
    required this.number,
    required this.department,
    required this.scheme,
    this.subjects = const [],
  });

  factory Semester.fromJson(Map<String, dynamic> json) {
    return Semester(
      number: json['number'] ?? 0,
      department: json['department'] ?? '',
      scheme: json['scheme'] ?? '',
      subjects:
          (json['subjects'] as List<dynamic>?)
              ?.map((e) => Subject.fromJson(e))
              .toList() ??
          [],
    );
  }
}
