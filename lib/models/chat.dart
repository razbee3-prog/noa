class Chat {
  final String id;
  String title;
  final DateTime createdAt;
  DateTime updatedAt;

  Chat({
    required this.id,
    required this.title,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();
}
