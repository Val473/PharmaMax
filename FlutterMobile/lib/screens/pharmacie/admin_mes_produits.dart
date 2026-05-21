import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'admin_produits.dart';

class AdminMesProduits extends StatefulWidget {
  const AdminMesProduits({super.key});

  @override
  State<AdminMesProduits> createState() => _AdminMesProduitsState();
}

class _AdminMesProduitsState extends State<AdminMesProduits> {
  List produits = [];
  bool loading = false;

  int adminId = 1; // 🔥 à remplacer par login réel

  @override
  void initState() {
    super.initState();
    loadProduits();
  }

  Future<void> loadProduits() async {
    setState(() => loading = true);

    final res = await ApiService.get(
      'admin/stock_pharmacie.php',
    );

    setState(() {
      produits = res['data'] ?? [];
      loading = false;
    });
  }

  Future<void> supprimer(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Supprimer ce produit ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.post('admin/stock_pharmacie.php', {"id": id});
      loadProduits();
    }
  }

  void modifier(Map p) {
    TextEditingController nom = TextEditingController(text: p['nom']);
    TextEditingController carton =
        TextEditingController(text: p['prix_carton']);
    TextEditingController plaquette =
        TextEditingController(text: p['prix_plaquette']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier produit"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nom),
            TextField(controller: carton),
            TextField(controller: plaquette),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await ApiService.post('admin/stock_pharmacie.php', {
                "id": p['id'],
                "nom": nom.text,
                "prix_carton": carton.text,
                "prix_plaquette": plaquette.text,
              });

              Navigator.pop(context);
              loadProduits();
            },
            child: const Text("Modifier"),
          )
        ],
      ),
    );
  }

  Future<void> ouvrirAjout() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminProduits(adminId: adminId),
      ),
    );

    if (result == true) {
      loadProduits(); // 🔥 recharge automatique
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Produits")),

      // 🔥 BOUTON AJOUT
      floatingActionButton: FloatingActionButton(
        onPressed: ouvrirAjout,
        child: const Icon(Icons.add),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : produits.isEmpty
              ? const Center(child: Text("Aucun produit ajouté"))
              : RefreshIndicator(
                  onRefresh: loadProduits,
                  child: ListView.builder(
                    itemCount: produits.length,
                    itemBuilder: (context, index) {
                      final p = produits[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.shopping_cart),
                          title: Text(p['nom']),
                          subtitle: Text(
                            "Carton: ${p['prix_carton']} FCFA\nPlaquette: ${p['prix_plaquette']} FCFA",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => modifier(p),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => supprimer(p['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}