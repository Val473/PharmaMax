import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardTableauBordService {
  /// 🔥 URL BASE API
  static const String baseUrl =
      "http://localhost/PharmaMax/admin/dashboard_tableau_bord.php";

  /// ===============================
  /// GET DASHBOARD DATA
  /// ===============================
  static Future<Map<String, dynamic>> getDashboard(
      int adminId) async {
    try {
      final url =
          Uri.parse("$baseUrl?admin_id=$adminId");

      final response =
          await http.get(url);

      if (response.statusCode == 200) {
        final data =
            jsonDecode(response.body);

        return data;
      } else {
        return {
          "success": false,
          "message":
              "Erreur serveur (${response.statusCode})"
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
}