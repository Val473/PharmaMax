import 'api_service.dart';
import '../models/ordonnance.dart';

class OrdonnanceService {
  static const String endpoint = 'ordonnance.php';

  static Future<List<Ordonnance>> getUserOrdonnances(int userId) async {
    final data = await ApiService.get('$endpoint?user_id=$userId');
    return (data as List).map((json) => Ordonnance.fromJson(json)).toList();
  }

  static Future<Map<String, dynamic>> sendOrdonnance(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateOrdonnance(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteOrdonnance(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}