import 'api_service.dart';
import '../models/user.dart';

class UserService {
  static const String endpoint = 'users.php';

  static Future<List<User>> getAllUsers() async {
    final data = await ApiService.get(endpoint);
    return (data as List).map((json) => User.fromJson(json)).toList();
  }

  static Future<User> getUser(int id) async {
    final data = await ApiService.get('$endpoint?id=$id');
    return User.fromJson(data);
  }

  static Future<Map<String, dynamic>> createUser(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateUser(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteUser(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }

  // Exemple login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    return await ApiService.post('login.php', {
      'email': email,
      'mot_de_passe': password,
    });
  }
}