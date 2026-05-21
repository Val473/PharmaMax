import 'api_service.dart';
import '../models/parametres_user.dart';

class ParametresUserService {
  static const String endpoint = 'parametres_users.php';

  static Future<ParametresUser> getParametres(int userId) async {
    final data = await ApiService.get('$endpoint?user_id=$userId');
    return ParametresUser.fromJson(data);
  }

  static Future<Map<String, dynamic>> createParametres(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateParametres(int userId, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?user_id=$userId', body);
  }
}