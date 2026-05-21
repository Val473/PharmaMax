import '../models/conversation.dart';
import 'api_service.dart';

class ConversationService {
  // Récupérer toutes les conversations d’un utilisateur
  static Future<List<Conversation>> getUserConversations(int userId) async {
    final response = await ApiService.get('conversation/user/$userId');
    // On suppose que le backend retourne une liste JSON
    final List<dynamic> data = response;
    return data.map((json) => Conversation.fromJson(json)).toList();
  }

  // Créer une nouvelle conversation
  static Future<Conversation> createConversation(int userId, int pharmacienId) async {
    final body = {
      'user_id': userId,
      'pharmacien_id': pharmacienId,
      'date_created': DateTime.now().toIso8601String(),
    };

    final response = await ApiService.post('conversation', body);
    return Conversation.fromJson(response);
  }

  // Récupérer une conversation spécifique par ID
  static Future<Conversation> getConversationById(int id) async {
    final response = await ApiService.get('conversation/$id');
    return Conversation.fromJson(response);
  }
}