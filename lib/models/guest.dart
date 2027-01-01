
class Guest {
  final String id;
  final String eventId;
  final String name;
  final String phone;
  final String email;
  final String status;

  Guest({
    required this.id,
    required this.eventId,
    required this.name,
    required this.phone,
    required this.email,
    this.status = 'Invited',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'name': name,
      'phone': phone,
      'email': email,
      'status': status,
    };
  }

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String? ?? '',
      status: json['status'] as String? ?? 'Invited',
    );
  }

  Guest copyWith({
    String? name,
    String? phone,
    String? email,
    String? status,
  }) {
    return Guest(
      id: id,
      eventId: eventId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      status: status ?? this.status,
    );
  }
}
