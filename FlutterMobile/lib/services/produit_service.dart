import 'api_service.dart';
import '../models/produit.dart';

class ProduitService {
  static const String endpoint = 'produits.php';

  static Future<List<Produit>> getAllProduits() async {
    final data = await ApiService.get(endpoint);
    return (data as List).map((json) => Produit.fromJson(json)).toList();
  }

  static Future<Produit> getProduit(int id) async {
    final data = await ApiService.get('$endpoint?id=$id');
    return Produit.fromJson(data);
  }

  static Future<Map<String, dynamic>> createProduit(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateProduit(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteProduit(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}