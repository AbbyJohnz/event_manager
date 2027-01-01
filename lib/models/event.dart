class Event {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime date;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
  });

  // Convert Event object into JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'date': date.toIso8601String(),
    };
  }

  // Convert JSON data back into Event object.
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }

  Event copyWith({
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? date,
  }) {
    return Event(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
    );
  }
}
