import 'api_service.dart';

class AuthService {

  static Future<dynamic> login(String email, String password) async {
    final response = await ApiService.post(
      'login.php', // adapte selon ton backend
      {
        "email": email,
        "mot_de_passe": password,
      },
    );

    return response;
  }
}