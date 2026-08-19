class StudentModel {
  String name;
  String studentId;
  String department;
  String semester;
  String email;
  String phone;
  String cgpa;

  StudentModel({
    required this.name,
    required this.studentId,
    required this.department,
    required this.semester,
    required this.email,
    required this.phone,
    required this.cgpa,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'studentId': studentId,
      'department': department,
      'semester': semester,
      'email': email,
      'phone': phone,
      'cgpa': cgpa,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      name: map['name'] ?? '',
      studentId: map['studentId'] ?? '',
      department: map['department'] ?? '',
      semester: map['semester'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      cgpa: map['cgpa'] ?? '3.42',
    );
  }
}