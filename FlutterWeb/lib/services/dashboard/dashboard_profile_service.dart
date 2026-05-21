import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardProfileService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  /// GET PROFILE
  static Future<Map<String, dynamic>>
      getProfile(int adminId) async {

    final res = await http.get(
      Uri.parse(
        "${baseUrl}get_admin_profile.php?admin_id=$adminId",
      ),
    );

    return jsonDecode(res.body);
  }

  /// UPDATE PROFILE
  static Future<Map<String, dynamic>>
      updateProfile({
    required int adminId,
    required String nom,
    required String email,
    required String telephone,
    required String adresse,
  }) async {

    final res = await http.post(
      Uri.parse(
        "${baseUrl}update_admin_profile.php",
      ),
      body: {
        "admin_id": adminId.toString(),
        "nom": nom,
        "email": email,
        "telephone": telephone,
        "adresse": adresse,
      },
    );

    return jsonDecode(res.body);
  }
}