class Event {
  final int id;
  final String name;
  final String description;

  final String? category;
  final DateTime? date;
  final String? location;
  final int? maxParticipants;
  final int? currentParticipants;
  final String? status;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Event({
    required this.id,
    required this.name,
    required this.description,
    this.category,
    this.date,
    this.location,
    this.maxParticipants,
    this.currentParticipants,
    this.status,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  // ------------------- fromJson -------------------
  factory Event.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? raw) =>
        raw == null || raw.isEmpty ? null : DateTime.tryParse(raw);

    return Event(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'],
      date: parseDate(json['date'] ?? json['start_date']),
      location: json['location'],
      maxParticipants: json['max_participants'] ?? json['max_attendees'],
      currentParticipants:
          json['current_participants'] ?? json['registrations_count'],
      status: json['status'],
      imageUrl: json['image_url'],
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }

  // ------------------- toJson -------------------
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        if (category != null) 'category': category,
        if (date != null) 'date': date!.toIso8601String(),
        if (location != null) 'location': location,
        if (maxParticipants != null) 'max_participants': maxParticipants,
        if (currentParticipants != null)
          'current_participants': currentParticipants,
        if (status != null) 'status': status,
        if (imageUrl != null) 'image_url': imageUrl,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

  // ------------------- helper getter -------------------
  bool get isFull =>
      maxParticipants != null &&
      currentParticipants != null &&
      currentParticipants! >= maxParticipants!;
}
