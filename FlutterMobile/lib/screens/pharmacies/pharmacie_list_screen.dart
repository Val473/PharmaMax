import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class PharmaciesScreen extends StatefulWidget {
  @override
  _PharmaciesScreenState createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends State<PharmaciesScreen> {
  List pharmacies = [];
  List filtered = [];
  bool isLoading = true;
  String search = "";

  Timer? refreshTimer;

  Set favoris = {};

  @override
  void initState() {
    super.initState();

    fetchPharmacies();

    refreshTimer = Timer.periodic(
      Duration(seconds: 15),
      (_) => fetchPharmacies(),
    );
  }

  void fetchPharmacies() async {
    try {
      final data = await ApiService.getPharmacies();

      setState(() {
        pharmacies = data;
        filtered = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  void filter(String value) {
    setState(() {
      search = value;
      filtered = pharmacies
          .where((p) => p['nom'].toLowerCase().contains(value.toLowerCase()))
          .toList();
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

  // 📞 APPEL
  void appeler(String tel) async {
    final Uri url = Uri.parse("tel:$tel");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  // 🗺️ MAPS
  void ouvrirMaps(String lat, String lng) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  // 📋 OPTIONS
  void showOptions(var p) {
    int id = int.parse(p['id'].toString());
    bool isFav = favoris.contains(id);

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          padding: EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.info),
                title: Text("Détails"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: Icon(Icons.phone),
                title: Text("Appeler"),
                onTap: () {
                  appeler(p['telephone']);
                },
              ),

              ListTile(
                leading: Icon(Icons.map),
                title: Text("Itinéraire"),
                onTap: () {
                  ouvrirMaps(p['latitude'], p['longitude']);
                },
              ),

              ListTile(
                leading: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                ),
                title: Text(
                  isFav ? "Retirer des favoris" : "Ajouter aux favoris",
                ),
                onTap: () {
                  toggleFavori(id);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Liste des pharmacies"),
        backgroundColor: Color(0xFF27AE60),
      ),

      body: Column(
        children: [
          // 🔍 SEARCH
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              onChanged: filter,
              decoration: InputDecoration(
                hintText: "Rechercher une pharmacie...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      var p = filtered[index];
                      int id = int.parse(p['id'].toString());
                      bool isFav = favoris.contains(id);

                      /// REMPLACE return Card(...) DANS ListView.builder
                      /// UNIQUEMENT LE CARD

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,

                        margin: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),

                          child: ListTile(
                            contentPadding: EdgeInsets.all(14),

                            onTap: () => showOptions(p),

                            leading: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Color(0xFF27AE60).withOpacity(0.10),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                Icons.local_pharmacy,
                                color: Color(0xFF27AE60),
                                size: 28,
                              ),
                            ),

                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p['nom'] ?? "",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),

                                if (p['garde'] == 1)
                                  TweenAnimationBuilder(
                                    tween: Tween<double>(begin: 0.8, end: 1.1),
                                    duration: Duration(milliseconds: 900),
                                    curve: Curves.easeInOut,
                                    builder: (context, value, child) {
                                      return Transform.scale(
                                        scale: value,
                                        child: child,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Text(
                                        "GARDE",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            subtitle: Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                p['ville'] ?? "",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 13,
                                ),
                              ),
                            ),

                            trailing: SizedBox(
                              width: 55,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => toggleFavori(id),
                                    child: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav ? Colors.red : Colors.grey,
                                      size: 24,
                                    ),
                                  ),

                                  SizedBox(height: 2),

                                  Text(
                                    "Fav",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
