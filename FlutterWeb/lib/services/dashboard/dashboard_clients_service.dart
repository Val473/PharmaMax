import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardClientsService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  /// =========================
  /// GET CLIENTS + STATS
  /// =========================
  static Future<Map<String, dynamic>>
      getClientsData() async {

    final response = await http.get(
      Uri.parse(
        "${baseUrl}dashboard_clients_full.php",
      ),
    );

    return jsonDecode(response.body);
  }

  /// =========================
  /// GET CLIENT DETAILS
  /// =========================
  static Future<Map<String, dynamic>>
      getClientDetails(
    int clientId,
  ) async {

    final response = await http.get(
      Uri.parse(
        "${baseUrl}dashboard_client_details.php?id=$clientId",
      ),
    );

    return jsonDecode(response.body);
  }
}