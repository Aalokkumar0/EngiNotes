class Subject {
  final String name;
  final String code;
  final String difficulty;
  final String department;
  final int semester;
  final String scheme;

  Subject({
    required this.name,
    required this.code,
    required this.difficulty,
    this.department = '',
    this.semester = 0,
    this.scheme = '',
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      difficulty: json['difficulty'] ?? '',
      department: json['department'] ?? '',
      semester: json['semester'] ?? 0,
      scheme: json['scheme'] ?? '',
    );
  }
}
