import 'dart:convert';
import 'package:http/http.dart' as http;

class PortalService {

  static const baseUrl =
      "http://localhost/PharmaMax/pharmacies/";

  static Future<Map<String, dynamic>>
      checkPharmacy(int adminId) async {

    final res = await http.get(
      Uri.parse(
        "${baseUrl}check_pharmacy.php?admin_id=$adminId",
      ),
    );

    return jsonDecode(res.body);
  }
}