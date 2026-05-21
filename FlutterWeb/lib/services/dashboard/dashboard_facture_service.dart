import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardFactureService {

  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  static Future<Map<String, dynamic>> getFacture(
      int commandeId) async {

    try {

      final res = await http.get(
        Uri.parse(
          "${baseUrl}dashboard_facture_commande.php?commande_id=$commandeId",
        ),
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