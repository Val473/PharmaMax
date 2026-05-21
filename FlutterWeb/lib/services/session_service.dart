import 'package:shared_preferences/shared_preferences.dart';

class SessionService {

  static Future<void> saveAdminId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("admin_id", id);
  }

  static Future<int?> getAdminId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("admin_id");
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}