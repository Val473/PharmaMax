class Conversation {
  final int id;
  final int userId;
  final int pharmacienId;
  final String dateCreated;

  Conversation({
    required this.id,
    required this.userId,
    required this.pharmacienId,
    required this.dateCreated,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        pharmacienId: int.parse(json['pharmacien_id'].toString()),
        dateCreated: json['date_created'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "pharmacien_id": pharmacienId,
        "date_created": dateCreated,
      };
}

class Message {
  final int id;
  final int conversationId;
  final int expediteurId;
  final String message;
  final String dateEnvoi;

  Message({
    required this.id,
    required this.conversationId,
    required this.expediteurId,
    required this.message,
    required this.dateEnvoi,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: int.parse(json['id'].toString()),
        conversationId: int.parse(json['conversation_id'].toString()),
        expediteurId: int.parse(json['expediteur_id'].toString()),
        message: json['message'],
        dateEnvoi: json['date_envoi'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "conversation_id": conversationId,
        "expediteur_id": expediteurId,
        "message": message,
        "date_envoi": dateEnvoi,
      };
}