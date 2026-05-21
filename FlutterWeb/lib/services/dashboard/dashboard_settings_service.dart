import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardSettingsService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  /// =========================
  /// GET SETTINGS
  /// =========================

  static Future<Map<String, dynamic>>
      getSettings(int adminId) async {

    final res = await http.get(
      Uri.parse(
        "${baseUrl}get_admin_settings.php?admin_id=$adminId",
      ),
    );

    return jsonDecode(res.body);
  }

  /// =========================
  /// SAVE SETTINGS
  /// =========================

  static Future<Map<String, dynamic>>
      saveSettings({

    required int adminId,

    required bool notifCommande,
    required bool notifStock,
    required bool notifClients,
    required bool modeSombre,
    required bool doubleAuth,

  }) async {

    final res = await http.post(

      Uri.parse(
        "${baseUrl}save_admin_settings.php",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({

        "admin_id": adminId,

        "notif_commande":
            notifCommande ? 1 : 0,

        "notif_stock":
            notifStock ? 1 : 0,

        "notif_clients":
            notifClients ? 1 : 0,

        "mode_sombre":
            modeSombre ? 1 : 0,

        "double_auth":
            doubleAuth ? 1 : 0,
      }),
    );

    return jsonDecode(res.body);
  }

  /// =========================
  /// UPDATE PASSWORD
  /// =========================

  static Future<Map<String, dynamic>>
      updatePassword({

    required int adminId,
    required String password,

  }) async {

    final res = await http.post(

      Uri.parse(
        "${baseUrl}update_admin_password.php",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({

        "admin_id": adminId,
        "password": password,

      }),
    );

    return jsonDecode(res.body);
  }
}