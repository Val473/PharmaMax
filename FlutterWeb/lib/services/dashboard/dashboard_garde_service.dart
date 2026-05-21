import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardGardeService {

  // ✔ LOCALHOST (comme tu utilises sur WEB)
  static const baseUrl = "http://localhost/PharmaMax/admin/";

  // 📌 GET GARDE + PLANNING
  static Future<Map<String, dynamic>> getGarde(int pharmacieId) async {
    final res = await http.get(
      Uri.parse("${baseUrl}get_garde.php?pharmacie_id=$pharmacieId"),
    );

    return jsonDecode(res.body);
  }

  // 📌 TOGGLE GARDE
  static Future<Map<String, dynamic>> toggleGarde(int pharmacieId, bool value) async {
    final res = await http.post(
      Uri.parse("${baseUrl}toggle_garde.php"),
      body: {
        "pharmacie_id": pharmacieId.toString(),
        "is_active": value ? "1" : "0",
      },
    );

    return jsonDecode(res.body);
  }

  // 📌 UPDATE PLANNING
  static Future<Map<String, dynamic>> updatePlanning(
    int id,
    String open,
    String close,
  ) async {
    final res = await http.post(
      Uri.parse("${baseUrl}update_planning.php"),
      body: {
        "id": id.toString(),
        "heure_ouverture": open,
        "heure_fermeture": close,
      },
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> createPlanning(
  int gardeId,
  String jour,
  String open,
  String close,
) async {
  final res = await http.post(
    Uri.parse("${baseUrl}create_planning.php"),
    body: {
      "garde_id": gardeId.toString(),
      "jour": jour,
      "heure_ouverture": open,
      "heure_fermeture": close,
    },
  );

  return jsonDecode(res.body);
}
}