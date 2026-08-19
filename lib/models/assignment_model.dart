class AssignmentModel {
  String id;
  String title;
  String course;
  String dueDate;
  bool completed;

  AssignmentModel({
    required this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.completed,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'dueDate': dueDate,
      'completed': completed,
    };
  }

  factory AssignmentModel.fromMap(Map<String, dynamic> map) {
    return AssignmentModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      course: map['course'] ?? '',
      dueDate: map['dueDate'] ?? '',
      completed: map['completed'] ?? false,
    );
  }
}