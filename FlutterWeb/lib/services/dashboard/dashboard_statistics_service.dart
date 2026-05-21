import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardStatisticsService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  static Future<Map<String, dynamic>>
      getStatistics() async {

    final res = await http.get(
      Uri.parse(
        "${baseUrl}dashboard_statistics.php",
      ),
    );

    return jsonDecode(res.body);
  }
}