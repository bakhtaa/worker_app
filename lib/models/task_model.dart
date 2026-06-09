class Task {
  final int? id;
  final String title;
  final String description;
  final String priority;      // 'low' | 'medium' | 'high'
  final String dueDate;       // format ISO yyyy-MM-dd
  final String? imagePath;    // chemin local image
  final bool isDone;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    this.imagePath,
    this.isDone = false,
  });

  // SQLite → objet
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id:          map['id'],
      title:       map['title'],
      description: map['description'],
      priority:    map['priority'],
      dueDate:     map['dueDate'],
      imagePath:   map['imagePath'],
      isDone:      map['isDone'] == 1,
    );
  }

  // objet → SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title':       title,
      'description': description,
      'priority':    priority,
      'dueDate':     dueDate,
      'imagePath':   imagePath,
      'isDone':      isDone ? 1 : 0,
    };
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? priority,
    String? dueDate,
    String? imagePath,
    bool? isDone,
  }) {
    return Task(
      id:          id          ?? this.id,
      title:       title       ?? this.title,
      description: description ?? this.description,
      priority:    priority    ?? this.priority,
      dueDate:     dueDate     ?? this.dueDate,
      imagePath:   imagePath   ?? this.imagePath,
      isDone:      isDone      ?? this.isDone,
    );
  }
}