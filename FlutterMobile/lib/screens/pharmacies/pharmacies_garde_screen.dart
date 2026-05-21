import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';

class PharmaciesGardeScreen extends StatefulWidget {
  @override
  State<PharmaciesGardeScreen> createState() => _PharmaciesGardeScreenState();
}

class _PharmaciesGardeScreenState extends State<PharmaciesGardeScreen>
    with SingleTickerProviderStateMixin {

  List pharmacies = [];
  bool loading = true;

  Set<int> favoris = {};

  @override
  void initState() {
    super.initState();
    fetchGarde();
  }

  void fetchGarde() async {
    final data = await ApiService.getPharmaciesGarde();

    setState(() {
      pharmacies = data;
      loading = false;
    });
  }

  void toggleFavori(int id) {
    setState(() {
      if (favoris.contains(id)) {
        favoris.remove(id);
      } else {
        favoris.add(id);
      }
    });
  }

  void appeler(String tel) async {
    final url = Uri.parse("tel:$tel");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void maps(String lat, String lng) async {
    final url = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$lat,$lng");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text("Pharmacies de garde"),
        backgroundColor: Colors.redAccent,
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: pharmacies.length,
              itemBuilder: (context, index) {

                final p = pharmacies[index];
                final id = int.parse(p['id'].toString());
                final isFav = favoris.contains(id);

                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.only(bottom: 12),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                      )
                    ],
                  ),

                  child: Padding(
                    padding: EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // 🔥 HEADER
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [

                            Row(
                              children: [
                                Icon(Icons.local_pharmacy,
                                    color: Colors.green),

                                SizedBox(width: 8),

                                Text(
                                  p['nom'] ?? "",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ],
                            ),

                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "GARDE",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            )
                          ],
                        ),

                        SizedBox(height: 8),

                        Text(p['ville'] ?? "",
                            style: TextStyle(color: Colors.grey)),

                        SizedBox(height: 10),

                        // 📍 ACTIONS
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceAround,

                          children: [

                            IconButton(
                              icon: Icon(Icons.phone,
                                  color: Colors.green),
                              onPressed: () =>
                                  appeler(p['telephone']),
                            ),

                            IconButton(
                              icon: Icon(Icons.map,
                                  color: Colors.blue),
                              onPressed: () => maps(
                                  p['latitude'].toString(),
                                  p['longitude'].toString()),
                            ),

                            IconButton(
                              icon: Icon(
                                isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  toggleFavori(id),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}