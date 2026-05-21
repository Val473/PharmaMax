import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost/PharmaMax/';

  // 🔹 GET

  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(Uri.parse('$baseUrl$endpoint'));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur GET: ${response.statusCode}');
    }
  }

  // 🔹 POST (FORM-DATA compatible PHP)

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    print("RAW RESPONSE => ${response.body}");

    return jsonDecode(response.body);
  }

  // 🔹 PUT (optionnel)

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      body: body.map((key, value) => MapEntry(key, value.toString())),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur PUT: ${response.statusCode}');
    }
  }

  // 🔹 DELETE

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(Uri.parse('$baseUrl$endpoint'));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur DELETE: ${response.statusCode}');
    }
  }

  //  PHARMACIES
  static Future<List> getPharmacies() async {
    final data = await get('pharmacies/pharmacies.php');
    return data['pharmacies'] ?? [];
  }

  //  PHARMACIES DE GARDE
static Future<List> getPharmaciesGarde() async {
  final res = await get('pharmacies/pharmacies.php?garde=1');

  if (res is Map && res.containsKey('pharmacies')) {
    return res['pharmacies'];
  }

  return [];
}

  // PRODUITS
  static Future<List> getProduits() async {
    final res = await get('produits/produits.php');

    print("API PRODUITS => $res");

    if (res is Map && res.containsKey('produits')) {
      return res['produits'];
    }

    return [];
  }

  //  RÉSERVATIONS
  static Future<List> getReservations(int userId) async {
    final res = await get('reservations/reservation.php?user_id=$userId');

    print("RES => $res");

    if (res is Map && res.containsKey('reservations')) {
      return res['reservations'];
    }

    return [];
  }

  //  RÉSERVER PRODUIT
  static Future<Map<String, dynamic>> reserverProduit({
    required int userId,
    required int produitId,
    required int pharmacieId,
    int quantity = 1,
    required double lat,
    required double lng,
  }) async {
    return await post('reservations/reservation.php', {
      "user_id": userId,
      "produit_id": produitId,
      "pharmacie_id": pharmacieId,
      "quantity": quantity,
      "lat": lat,
      "lng": lng,
    });
  }

  //  ANNULER RÉSERVATION
  static Future<Map<String, dynamic>> annulerReservation(
    int reservationId,
  ) async {
    return await post('reservations/reservation_annuler.php', {
      "reservation_id": reservationId,
    });
  }

  // ADMIN STOCK

  static Future addProduit(Map data) async {
    final data = await get("admin/stock_pharmacie.php");
    return data['stock_pharmacie'] ?? [];
  }

   // PHARMACIE ADMIN

static Future<Map<String, dynamic>> addPharmacie({
  required String nom,
  required String adresse,
  required String ville,
  required String telephone,
  required String email,
  double? latitude,
  double? longitude,
  int proprietaire = 1,
  int isGarde = 0,
}) async {

  return await post('pharmacies/pharmacies.php', {
    "nom": nom,
    "adresse": adresse,
    "ville": ville,
    "telephone": telephone,
    "email": email,
    "latitude": latitude,
    "longitude": longitude,
    "proprietaire": proprietaire,
    "is_garde": isGarde,
  });
}

// GARDE

static Future<Map<String, dynamic>> updatePharmacie({
  required int id,
  int? isGarde,
  String? nom,
  String? ville,
}) async {

  Map<String, dynamic> body = {};

  if (isGarde != null) body["is_garde"] = isGarde;
  if (nom != null) body["nom"] = nom;
  if (ville != null) body["ville"] = ville;

  return await put('pharmacies/pharmacies.php?id=$id', body);
}

// DELETE

static Future<Map<String, dynamic>> deletePharmacie(int id) async {
  return await delete('pharmacies/pharmacies.php?id=$id');
}


// PHARMACIE FAVORIS

  static Future<Map<String, dynamic>> addFavoriPharmacie({
    required int userId,
    required int pharmacieId,
  }) async {
    return await post("favoris/favoris.php", {
      "user_id": userId,
      "pharmacie_id": pharmacieId,
    });
  }

static Future<List> getFavorisPharmacies(int userId) async {
  final res = await get("favoris/favoris.php?user_id=$userId");

  if (res is Map && res.containsKey("favoris")) {
    return res["favoris"];
  }

  return [];
}

static Future deleteFavoriPharmacie(int id) async {
  return await delete("favoris/favoris.php?id=$id");
}
}
