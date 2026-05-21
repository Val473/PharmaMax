import 'api_service.dart';
import '../models/notification.dart';

class NotificationService {
  static const String endpoint = 'notification.php';

  static Future<List<NotificationModel>> getUserNotifications(int userId) async {
    final data = await ApiService.get('$endpoint?user_id=$userId');
    return (data as List).map((json) => NotificationModel.fromJson(json)).toList();
  }

  static Future<Map<String, dynamic>> createNotification(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateNotification(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteNotification(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}