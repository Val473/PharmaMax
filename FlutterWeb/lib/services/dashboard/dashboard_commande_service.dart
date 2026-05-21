import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardCommandeService {

  // =========================
  // BASE URL
  // =========================

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  // =========================
  // GET COMMANDES
  // =========================

  static Future<List<dynamic>> getCommandes(
      int adminId) async {
    try {
      final res = await http.get(
        Uri.parse(
          "${baseUrl}dashboard_commandes.php?admin_id=$adminId",
        ),
      );

      final data = jsonDecode(res.body);

      if (data["success"] == true) {
        return data["commandes"];
      }

      return [];
    } catch (e) {
      return [];
    }
  }


  static Future<Map<String, dynamic>> updateStockCommande({
  required int commandeId,
  required String action, // confirm / cancel
}) async {

  final res = await http.post(
    Uri.parse("${baseUrl}dashboard_stock_update.php"),
    body: {
      "commande_id": commandeId.toString(),
      "action": action,
    },
  );

  return jsonDecode(res.body);
}

  // =========================
  // DETAILS COMMANDE
  // =========================

  static Future<List<dynamic>> getDetails(
      int commandeId) async {
    try {
      final res = await http.get(
        Uri.parse(
          "${baseUrl}dashboard_commande_details.php?commande_id=$commandeId",
        ),
      );

      final data = jsonDecode(res.body);

      if (data["success"] == true) {
        return data["details"];
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // =========================
  // CONFIRMER COMMANDE
  // =========================

  static Future<Map<String, dynamic>> confirmCommande(
      int commandeId) async {
    try {
      final res = await http.post(
        Uri.parse(
          "${baseUrl}dashboard_confirm_commande.php",
        ),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "commande_id": commandeId,
        }),
      );

      return jsonDecode(res.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Erreur serveur"
      };
    }
  }

  // =========================
  // ANNULER COMMANDE
  // =========================

  static Future<Map<String, dynamic>> cancelCommande(
      int commandeId) async {
    try {
      final res = await http.post(
        Uri.parse(
          "${baseUrl}dashboard_cancel_commande.php",
        ),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "commande_id": commandeId,
        }),
      );

      return jsonDecode(res.body);
    } catch (e) {
      return {
        "success": false,
        "message": "Erreur serveur"
      };
    }
  }
}