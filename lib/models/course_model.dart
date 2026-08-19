class CourseModel {
  String id;
  String name;
  String code;
  String teacher;
  String credits;
  String progress;

  CourseModel({
    required this.id,
    required this.name,
    required this.code,
    required this.teacher,
    required this.credits,
    required this.progress,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'teacher': teacher,
      'credits': credits,
      'progress': progress,
    };
  }

  factory CourseModel.fromMap(Map<String, dynamic> map) {
    return CourseModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      teacher: map['teacher'] ?? '',
      credits: map['credits'] ?? '3',
      progress: map['progress'] ?? '0',
    );
  }
}