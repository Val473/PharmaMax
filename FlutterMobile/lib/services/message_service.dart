import 'api_service.dart';
import '../models/message.dart';


class MessageService {
  static const String endpoint = 'message.php';

  static Future<List<Message>> getMessages(int conversationId) async {
    final data = await ApiService.get('$endpoint?conversation_id=$conversationId');
    return (data as List).map((json) => Message.fromJson(json)).toList();
  }

  static Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> deleteMessage(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}