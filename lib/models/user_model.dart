class User {
  final int id;
  final String name;
  final String email;
  final String studentNumber;
  final String major;
  final int classYear;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.studentNumber,
    required this.major,
    required this.classYear,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _parseInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      major: json['major']?.toString() ?? '',
      classYear: _parseInt(json['class_year']) ?? 0,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'student_number': studentNumber,
      'major': major,
      'class_year': classYear,
    };
  }
}