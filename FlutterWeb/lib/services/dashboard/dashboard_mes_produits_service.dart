import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardMesProduitsService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  // =========================
  // GET MES PRODUITS
  // =========================

  static Future<List<dynamic>> getMesProduits(
      int adminId) async {

    try {

      final response = await http.get(

        Uri.parse(
          "${baseUrl}dashboard_mes_produits.php?admin_id=$adminId",
        ),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {

        return data["produits"];

      } else {

        return [];
      }

    } catch (e) {

      return [];
    }
  }


  // =========================
  // DELETE PRODUIT
  // =========================

  static Future<Map<String, dynamic>>
      deleteProduit(int id) async {

    try {

      final response = await http.get(

        Uri.parse(
          "${baseUrl}dashboard_delete_produit.php?id=$id",
        ),
      );

      return jsonDecode(response.body);

    } catch (e) {

      return {
        "success": false,
        "message": "Erreur serveur"
      };
    }
  }

  // =========================
  // UPDATE PRODUIT
  // =========================

  static Future<Map<String, dynamic>>
      updateProduit(
    Map<String, dynamic> data,
  ) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${baseUrl}dashboard_update_produit.php",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode(data),
      );

      return jsonDecode(response.body);

    } catch (e) {

      return {
        "success": false,
        "message": "Erreur serveur"
      };
    }
  }
}