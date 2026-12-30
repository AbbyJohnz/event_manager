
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
