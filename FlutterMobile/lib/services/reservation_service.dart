import 'api_service.dart';
import '../models/reservation.dart';

class ReservationService {
  static const String endpoint = 'reservation.php';

  static Future<List<Reservation>> getReservationsByUser(int userId) async {
    final data = await ApiService.get('$endpoint?user_id=$userId');
    return (data as List).map((json) => Reservation.fromJson(json)).toList();
  }

  static Future<Map<String, dynamic>> createReservation(Map<String, dynamic> body) async {
    return await ApiService.post(endpoint, body);
  }

  static Future<Map<String, dynamic>> updateReservation(int id, Map<String, dynamic> body) async {
    return await ApiService.put('$endpoint?id=$id', body);
  }

  static Future<Map<String, dynamic>> deleteReservation(int id) async {
    return await ApiService.delete('$endpoint?id=$id');
  }
}