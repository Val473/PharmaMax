import 'dart:convert';

import 'package:http/http.dart'
    as http;

class DashboardStockService {

  // =========================
  // BASE URL
  // =========================

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  // =========================
  // GET STOCKS
  // =========================

  static Future<List<dynamic>>
      getStocks(int adminId) async {

    try {

      final response = await http.get(

        Uri.parse(
          "${baseUrl}dashboard_stock.php?admin_id=$adminId",
        ),
      );

      final data =
          jsonDecode(response.body);

      if (data["success"] == true) {

        return data["stocks"];

      } else {

        return [];
      }

    } catch (e) {

      return [];
    }
  }

  // =========================
  // ADD STOCK
  // =========================

  static Future<Map<String, dynamic>>
      addStock({

    required int produitId,
    required int quantity,

  }) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${baseUrl}dashboard_add_stock.php",
        ),

        headers: {
          "Content-Type":
              "application/json",
        },

        body: jsonEncode({

          "produit_id":
              produitId,

          "quantity":
              quantity,
        }),
      );

      return jsonDecode(
        response.body,
      );

    } catch (e) {

      return {

        "success": false,

        "message":
            "Erreur serveur",
      };
    }
  }

  // =========================
  // REMOVE STOCK
  // =========================

  static Future<Map<String, dynamic>>
      removeStock({

    required int produitId,
    required int quantity,

  }) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${baseUrl}dashboard_remove_stock.php",
        ),

        headers: {
          "Content-Type":
              "application/json",
        },

        body: jsonEncode({

          "produit_id":
              produitId,

          "quantity":
              quantity,
        }),
      );

      return jsonDecode(
        response.body,
      );

    } catch (e) {

      return {

        "success": false,

        "message":
            "Erreur serveur",
      };
    }
  }

  // =========================
  // HISTORIQUE STOCK
  // =========================

  static Future<List<dynamic>>
      getHistorique(
    int produitId,
  ) async {

    try {

      final response = await http.get(

        Uri.parse(
          "${baseUrl}dashboard_stock_history.php?produit_id=$produitId",
        ),
      );

      final data =
          jsonDecode(response.body);

      if (data["success"] == true) {

        return data["historique"];

      } else {

        return [];
      }

    } catch (e) {

      return [];
    }
  }

  /// =========================
  /// CONFIRM / CANCEL COMMANDE
  /// =========================
  static Future<Map<String, dynamic>> updateStockCommande({
    required int commandeId,
    required String action, // confirm | cancel
  }) async {

    try {

      final response = await http.post(
        Uri.parse("${baseUrl}dashboard_stock_update.php"),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({
          "commande_id": commandeId,
          "action": action,
        }),
      );

      return jsonDecode(response.body);

    } catch (e) {
      return {
        "success": false,
        "message": "Erreur serveur : $e",
      };
    }
  }

  static Future<List<dynamic>> getStockAlerts(int adminId) async {

  final res = await http.get(
    Uri.parse("${baseUrl}dashboard_stock_alert.php?admin_id=$adminId"),
  );

  final data = jsonDecode(res.body);

  if (data["success"] == true) {
    return data["alerts"];
  }

  return [];
}
}
