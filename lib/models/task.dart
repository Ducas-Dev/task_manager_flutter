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

  // ===========================================================
  // MODEL → MAP
  // ===========================================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': description,
      'priority': priority,
      'color': color,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  // ===========================================================
  // MAP → MODEL
  // ===========================================================

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['content'] as String,
      priority: map['priority'] as String,
      color: map['color'] as String,
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'])
          : null,
    );
  }

  // ===========================================================
  // COPY WITH
  // ===========================================================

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
