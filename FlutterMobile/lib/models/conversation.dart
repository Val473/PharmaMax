

class Conversation {
  final int id;
  final int userId;
  final int pharmacienId;
  final DateTime dateCreated;

  Conversation({
    required this.id,
    required this.userId,
    required this.pharmacienId,
    required this.dateCreated,
  });

  // Convertir JSON en objet Dart
  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      pharmacienId: int.parse(json['pharmacien_id'].toString()),
      dateCreated: DateTime.parse(json['date_created']),
    );
  }

  // Convertir objet Dart en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'pharmacien_id': pharmacienId,
      'date_created': dateCreated.toIso8601String(),
    };
  }
}