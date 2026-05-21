import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';

class ReservationsScreen extends StatefulWidget {
  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {

  List reservations = [];
  bool loading = true;

  int userId = 1; // 

  @override
  void initState() {
    super.initState();
    fetchReservations();
  }

  Future<void> fetchReservations() async {
    final data = await ApiService.getReservations(userId);
    print("RESERVATIONS : $data");

    setState(() {
      reservations = data;
      loading = false;
    });
  }

  Future<void> annuler(int id) async {
    await ApiService.delete("reservations/reservation.php?id=$id");
    fetchReservations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),

      appBar: AppBar(
        title: Text("Mes réservations"),
        backgroundColor: Color(0xFF27AE60),
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: reservations.length,
              itemBuilder: (context, index) {

                final r = reservations[index];

                return Container(
  margin: EdgeInsets.all(10),
  padding: EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(color: Colors.black12, blurRadius: 6),
    ],
  ),

  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      // 🏥 PHARMACIE CONTAINER
      Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.local_pharmacy, color: Colors.green, size: 20),
            SizedBox(width: 8),
            Text(
              r['pharmacie_nom'] ?? "",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      SizedBox(height: 10),

      // 💊 PRODUIT CONTAINER
      Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          r['produit_nom'] ?? "",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      SizedBox(height: 10),

      // 📦 INFOS CONTAINER
      Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Ville: ${r['ville'] ?? ''}"),
            Text("💰 Prix : ${r['price']} FCFA"),
            Text("📦 Quantité : ${r['quantity']}"),
            Text("📅 Date : ${r['date_reservation']}"),
          ],
        ),
      ),

      SizedBox(height: 12),

      // ⚡ ACTIONS CONTAINER
      Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            // 📍 LOCATION
            IconButton(
              icon: Icon(Icons.location_on, color: Colors.red),
              onPressed: () {
                final lat = r['latitude'];
                final lng = r['longitude'];

                final url =
                    "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

                launchUrl(Uri.parse(url));
              },
            ),

            // 📞 APPEL
            IconButton(
              icon: Icon(Icons.call, color: Colors.blue),
              onPressed: () {
                final phone = r['telephone'];
                launchUrl(Uri.parse("tel:$phone"));
              },
            ),

            // ❌ ANNULER
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                annuler(r['id']);
              },
              child: Text("Annuler"),
            ),
          ],
        ),
      ),
    ],
  ),
);
              },
            ),
    );
  }

  Widget statusBadge(String status) {

    Color color;

    if (status == "valide") {
      color = Colors.green;
    } else if (status == "expire") {
      color = Colors.red;
    } else {
      color = Colors.orange;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
}