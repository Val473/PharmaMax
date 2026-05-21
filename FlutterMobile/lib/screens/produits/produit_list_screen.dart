import 'package:flutter/material.dart';
import 'package:flutter_test_1/screens/reservations/quantite_dialog.dart';
import '../../services/api_service.dart';

class ProduitsScreen extends StatefulWidget {
  @override
  _ProduitsScreenState createState() => _ProduitsScreenState();
}

class _ProduitsScreenState extends State<ProduitsScreen> {
  List produits = [];
  List filtered = [];
  bool isLoading = true;
  String search = "";

  double? get userLat => null;

  double? get userLng => null;

  @override
  void initState() {
    super.initState();
    fetchProduits();
  }

  Future<void> reserverProduit(var p, int qty) async {
    try {
      final res = await ApiService.reserverProduit(
        userId: 1,
        produitId: int.parse(p['id'].toString()),
        pharmacieId: int.parse(p['pharmacie_id'].toString()),
        quantity: qty,
        lat: userLat ?? 0,
        lng: userLat ?? 0,
      );

      print("RES => $res");

      if (res['status'] == "success") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Réservation réussie")));

        Navigator.pushNamed(context, "/reservations");
      } else {
        throw Exception(res['message']);
      }
    } catch (e) {
      print("ERROR => $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur réservation")));
    }
  }

  void fetchProduits() async {
    try {
      final data = await ApiService.getProduits();
      print("PRODUITS : $data");

      setState(() {
        produits = data;
        filtered = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);
    }
  }

  void filter(String value) {
    setState(() {
      search = value;
      filtered = produits
          .where((p) => p['nom'].toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  void reserver(var produit) async {
    try {
      final res = await ApiService.reserverProduit(
        userId: 1,
        produitId: int.parse(produit['id'].toString()),
        pharmacieId: int.parse(produit['pharmacie_id'].toString()),
        quantity: 1,
        lat: userLat ?? 0,
        lng: userLng ?? 0,
      );

      print("RES => $res");

      if (res['status'] == "success") {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Réservation réussie")));

        Navigator.pushNamed(context, "/reservation");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? "Erreur réservation")),
        );
      }
    } catch (e) {
      print("ERROR => $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur réseau réservation")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Médicaments"),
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
                hintText: "Rechercher un médicament...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          //  LIST
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      var p = filtered[index];

                      // ICI TU METS LE STOCK
                      int stock = int.tryParse(p['stock'].toString()) ?? 0;

                      return Card(
                        margin: EdgeInsets.all(10),
                        child: ListTile(
                          leading: Icon(Icons.medication, color: Colors.green),

                          title: Text(p['nom'] ?? "Produit"),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${p['price']} FCFA"),

                              SizedBox(height: 5),

                              Text(
                                stock > 0 ? "Disponible" : "Rupture",
                                style: TextStyle(
                                  color: stock > 0
                                      ? const Color.fromARGB(255, 140, 212, 142)
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          // BOUTON RESERVER
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: stock > 0
                                  ? Color(0xFF27AE60)
                                  : Colors.grey,
                            ),

                            onPressed: stock > 0
                                ? () {
                                    showDialog(
                                      context: context,
                                      builder: (context) =>
                                          QuantiteDialog(produit: p),
                                    );
                                  }
                                : null,

                            child: Text("Réserver"),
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
