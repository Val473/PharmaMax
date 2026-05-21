class NotificationModel {
  final int id;
  final int userId;
  final String message;
  final String type;
  final bool lu;
  final String dateNotification;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.message,
    required this.type,
    required this.lu,
    required this.dateNotification,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: int.parse(json['id'].toString()),
        userId: int.parse(json['user_id'].toString()),
        message: json['message'],
        type: json['type'],
        lu: json['lu'] == 1,
        dateNotification: json['date_notification'],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "message": message,
        "type": type,
        "lu": lu ? 1 : 0,
        "date_notification": dateNotification,
      };
}