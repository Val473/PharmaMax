import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  List favoris = [];
  bool loading = true;

  int userId = 1; 

  @override
  void initState() {
    super.initState();
    loadFavoris();
  }

Future<void> loadFavoris() async {
  final res = await ApiService.get("favoris/favoris.php?user_id=1");

  print("FAVORIS => $res");

  if (res['status'] == "success") {
    setState(() {
      favoris = res['favoris'];
      loading = false;
    });
  } else {
    setState(() {
      loading = false;
    });
  }
}

  Future<void> removeFavorite(String id) async {
    await ApiService.post('favoris/favoris.php', {
      "user_id": userId.toString(),
      "pharmacie_id": id,
    });

    await loadFavoris();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Favoris"),
        backgroundColor: const Color(0xFF27AE60),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favoris.isEmpty
          ? const Center(child: Text("Aucun favori"))
          : ListView.builder(
  itemCount: favoris.length,
  itemBuilder: (context, index) {
    final f = favoris[index];

    return Card(
      child: ListTile(
        leading: Icon(Icons.local_pharmacy, color: Colors.green),
        title: Text(f['nom']),
        subtitle: Text(f['ville'] ?? ""),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            IconButton(
              icon: Icon(Icons.location_on),
              onPressed: () {
                final url =
                    "https://www.google.com/maps/search/?api=1&query=${f['latitude']},${f['longitude']}";

                launchUrl(Uri.parse(url));
              },
            ),

            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                ApiService.deleteFavoriPharmacie(f['id']);
              },
            ),
          ],
        ),
      ),
    );
  },
)
    );
  }
}
