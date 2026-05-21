import 'api_service.dart';
import '../models/commande.dart';

class CommandeService {
  static const String endpoint = 'commande.php';

  static Future<List<Commande>> getAllCommandes() async {
    final data = await ApiService.get(endpoint);
    return (data as List).map((json) => Commande.fromJson(json)).toList();
  }

  static Future<Commande> getCommande(int id) async {
    final data = await ApiService.get('$endpoint?id=$id');
    return Commande.fromJson(data);
  }

  static Future<Map<String, dynamic>> createCommande(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateCommande(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteCommande(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}