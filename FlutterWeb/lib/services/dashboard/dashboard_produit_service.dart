import 'dart:convert';

import 'package:http/http.dart' as http;

class DashboardProduitService {

  /// URL API
  static const String baseUrl =
      "http://localhost/PharmaMax/admin/";

  /// AJOUT PRODUIT
  static Future<Map<String, dynamic>>
      ajouterProduit({

    required int adminId,
    required String nom,
    required String categorie,
    required String prix,
    required String stock,
    required String description,

  }) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${baseUrl}dashboard_add_produit.php",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "admin_id": adminId,

          "nom": nom,

          "categorie": categorie,

          "prix": prix,

          "stock": stock,

          "description": description,

        }),
      );

      final data = jsonDecode(response.body);

      return data;

    } catch (e) {

      return {
        "success": false,
        "message":
            "Erreur connexion serveur"
      };
    }
  }

  /// MES PRODUITS
  
  static Future<Map<String, dynamic>> getProduits(int adminId) async {
  final response = await http.get(
    Uri.parse(
      "${baseUrl}dashboard_mes_produits.php?admin_id=$adminId",
    ),
  );

  return jsonDecode(response.body);
}

/// CRUD PRODUIT

static Future<Map<String, dynamic>> updateProduit(
  Map<String, dynamic> data
) async {
  final res = await http.post(
    Uri.parse("${baseUrl}dashboard_update_produit.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(data),
  );

  return jsonDecode(res.body);
}

static Future<Map<String, dynamic>> deleteProduit(int id) async {
  final res = await http.get(
    Uri.parse("${baseUrl}dashboard_delete_produit.php?id=$id"),
  );

  return jsonDecode(res.body);
}


static Future<List<dynamic>> getMesProduits(int adminId) async {
  final res = await http.get(
    Uri.parse(
      "${baseUrl}dashboard_mes_produits.php?admin_id=$adminId",
    ),
  );

  final data = jsonDecode(res.body);

  if (data["success"] == true) {
    return data["produits"];
  } else {
    return [];
  }
}
}
