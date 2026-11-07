class Task {
  final int? id;
  final String title;
  final String description;
  final String priority;
  final String color;
  final DateTime? dueDate;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.color,
    this.dueDate,
  });

  // MODEL → MAP
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'color': color,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  // MAP → MODEL
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title']?.toString() ?? '',
      description: (map['description'] ?? map['content'] ?? '').toString(),
      priority: map['priority']?.toString() ?? 'moyenne',
      color: map['color']?.toString() ?? 'blue',
      dueDate: map['dueDate'] != null
          ? DateTime.tryParse(map['dueDate'].toString())
          : null,
    );
  }

  // COPY WITH
  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? priority,
    String? color,
    DateTime? dueDate,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      color: color ?? this.color,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
