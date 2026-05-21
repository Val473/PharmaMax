import 'api_service.dart';
import '../models/pharmacie.dart';

class PharmacieService {
  static const String endpoint = 'pharmacies.php';

  static Future<List<Pharmacie>> getAllPharmacies() async {
    final data = await ApiService.get(endpoint);
    return (data as List).map((json) => Pharmacie.fromJson(json)).toList();
  }

  static Future<Pharmacie> getPharmacie(int id) async {
    final data = await ApiService.get('$endpoint?id=$id');
    return Pharmacie.fromJson(data);
  }

  static Future<Map<String, dynamic>> createPharmacie(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updatePharmacie(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deletePharmacie(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}