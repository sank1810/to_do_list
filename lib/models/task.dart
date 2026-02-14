class Task {
  final int? id;
  final String name;
  final String? description;
  bool isCompleted;

  Task({
    this.id,
    required this.name,
    required this.description,
    required this.isCompleted,
  });

  factory Task.fromJson({required Map<String, dynamic> json}) {
    return Task(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      isCompleted: json['isCompleted'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }
}
