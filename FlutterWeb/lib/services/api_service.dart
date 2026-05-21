import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  /// BASE URL WEB
  
  static const String baseUrl =
      "http://localhost/PharmaMax/";

  /// Si téléphone physique :
  /// static const String baseUrl =
  /// "http://192.168.1.10/PharmaMax/";


  /// GET
  
  static Future<dynamic> get(
    String endpoint,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl$endpoint"),
      headers: {
        "Accept":
            "application/json",
      },
    );

    return _handleResponse(
      response,
    );
  }

 
  /// POST JSON
 
 static Future<Map<String, dynamic>> post(
  String endpoint,
  Map<String, dynamic> data,
) async {

  final response = await http.post(

    Uri.parse("$baseUrl/$endpoint"),

    body: data.map(
      (key, value) =>
          MapEntry(key, value.toString()),
    ),
  );

  print("STATUS => ${response.statusCode}");
  print("BODY => ${response.body}");

  return jsonDecode(response.body);
}

  
  /// PUT JSON
  
  static Future<Map<String, dynamic>>
      put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response =
        await http.put(
      Uri.parse(
          "$baseUrl$endpoint"),
      headers: {
        "Content-Type":
            "application/json",
        "Accept":
            "application/json",
      },
      body: jsonEncode(body),
    );

    return _handleResponse(
      response,
    );
  }


  /// DELETE

  static Future<Map<String, dynamic>>
      delete(
    String endpoint,
  ) async {
    final response =
        await http.delete(
      Uri.parse(
          "$baseUrl$endpoint"),
      headers: {
        "Accept":
            "application/json",
      },
    );

    return _handleResponse(
      response,
    );
  }


  /// RESPONSE HANDLER
 
  static dynamic _handleResponse(
    http.Response response,
  ) {
    print(
        "STATUS => ${response.statusCode}");
    print(
        "BODY => ${response.body}");

    if (response.statusCode >=
            200 &&
        response.statusCode <
            300) {
      return jsonDecode(
          response.body);
    } else {
      throw Exception(
        "Erreur serveur ${response.statusCode}",
      );
    }
  }

  
  /// AUTH
 

  static Future<Map<String, dynamic>>
      register({
    required String nom,
    required String email,
    required String password,
  }) async {
    return await post(
      "admin/register.php",
      {
        "nom": nom,
        "email": email,
        "password": password,
      },
    );
  }

static Future<Map<String, dynamic>> login(
  String email,
  String password,
) async {

  final res = await http.post(
    Uri.parse("$baseUrl/admin/login.php"),
    body: {
      "email": email,
      "password": password,
    },
  );

  return jsonDecode(res.body);
}

  static Future<Map<String, dynamic>>
      verifyOtp({
    required int adminId,
    required String code,
  }) async {
    return await post(
      "admin/verify_otp.php",
      {
        "admin_id": adminId,
        "code": code,
      },
    );
  }

  static Future<Map<String, dynamic>>
      resendOtp({
    required int adminId,
  }) async {
    return await post(
      "admin/resend_otp.php",
      {
        "admin_id": adminId,
      },
    );
  }

  static Future<Map<String, dynamic>>
      forgotPassword({
    required String email,
  }) async {
    return await post(
      "admin/forgot_password.php",
      {
        "email": email,
      },
    );
  }


    /// PHARMACIE ADMIN
 
/// =======================================================
/// CREATE PHARMACY
/// =======================================================


static Future<Map<String, dynamic>>
createPharmacy(
  Map<String, dynamic> data,
) async {

  return await post(
    "pharmacies/pharmacies.php",
    data,
  );
}

/// =======================================================
/// MY PHARMACY
/// =======================================================

static Future<Map<String, dynamic>>
    myPharmacy(
  int adminId,
) async {

  return await get(
    "pharmacies/my_pharmacy.php?admin_id=$adminId",
  );
}


  


  /// PRODUITS
 

  static Future<List<dynamic>>
      getProduits() async {
    final res = await get(
      "produits/produits.php",
    );

    return res["produits"] ??
        [];
  }

  /// ==================================================
  /// STOCK
  /// ==================================================

  static Future<List<dynamic>>
      getStock() async {
    final res = await get(
      "admin/stock_pharmacie.php",
    );

    return res["stock"] ?? [];
  }

  /// ==================================================
  /// RESERVATIONS
  /// ==================================================

  static Future<List<dynamic>>
      getReservations(
    int adminId,
  ) async {
    final res = await get(
      "reservations/reservation.php?admin_id=$adminId",
    );

    return res["reservations"] ??
        [];
  }
}