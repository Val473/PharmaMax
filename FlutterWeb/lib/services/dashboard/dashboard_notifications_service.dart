import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardNotificationsService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  static Future<Map<String, dynamic>> getNotifications() async {

    final res = await http.get(
      Uri.parse("${baseUrl}dashboard_notifications.php"),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> readAll() async {

    final res = await http.post(
      Uri.parse("${baseUrl}dashboard_notifications_read_all.php"),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> clearAll() async {

    final res = await http.post(
      Uri.parse("${baseUrl}dashboard_notifications_clear.php"),

    );

    return jsonDecode(res.body);
  }

   
  static Future<void> markAsRead(int id) async {
    final res = await http.post(
      Uri.parse("${baseUrl}dashboard_mark_as_read.php"),
      body: {"id": id.toString()},
    );

    return jsonDecode(res.body);
 }

} 