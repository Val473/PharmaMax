import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_mes_produits_service.dart';

class AdminMesProduitsScreen extends StatefulWidget {
  const AdminMesProduitsScreen({super.key});

  @override
  State<AdminMesProduitsScreen> createState() => _AdminMesProduitsScreenState();
}

class _AdminMesProduitsScreenState extends State<AdminMesProduitsScreen> {
  void showEditModal(Map<String, dynamic> produit) {
    final nom = TextEditingController(text: produit["nom"]);

    final prix = TextEditingController(text: produit["prix"].toString());

    final description = TextEditingController(
      text: produit["description"] ?? "",
    );

    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text("Modifier produit"),

          content: SizedBox(
            width: 420,

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nom,
                    decoration: const InputDecoration(labelText: "Nom produit"),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: prix,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Prix"),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: description,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: "Description"),
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Annuler"),
            ),

            ElevatedButton(
              onPressed: () async {
                final res = await DashboardMesProduitsService.updateProduit({
                  "id": produit["id"],

                  "nom": nom.text,

                  "prix": prix.text,

                  "description": description.text,

                  "categorie_id": 1,

                  "expiration_date": produit["expiration_date"],
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(res["message"])));

                fetchProduits();
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff16A34A),
                foregroundColor: Colors.white,
              ),

              child: const Text("Enregistrer"),
            ),
          ],
        );
      },
    );
  }

  bool loading = false;

  List<dynamic> produits = [];

  @override
  void initState() {
    super.initState();
    fetchProduits();
  }

  Future<void> fetchProduits() async {
    setState(() => loading = true);

    final data = await DashboardMesProduitsService.getMesProduits(1);

    setState(() {
      produits = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(
            child: CircularProgressIndicator(color: Color(0xff16A34A)),
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "📦 Mes produits",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: produits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final p = produits[index] as Map<String, dynamic>;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xff16A34A).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.medication,
                              color: Color(0xff16A34A),
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p["nom"],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p["categorie"],
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${p["prix"]} FCFA",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Stock: ${p["stock"]}",
                                style: TextStyle(
                                  color: p["stock"] > 5
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(width: 10),

                          PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: "edit",
                                child: Text("Modifier"),
                              ),
                              const PopupMenuItem(
                                value: "delete",
                                child: Text("Supprimer"),
                              ),
                            ],
                            onSelected: (value) async {
                              // =====================
                              // MODIFIER
                              // =====================

                              if (value == "edit") {
                                showEditModal(p);
                              }

                              // =====================
                              // DELETE
                              // =====================

                              if (value == "delete") {
                                final res =
                                    await DashboardMesProduitsService.deleteProduit(
                                      p["id"],
                                    );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res["message"])),
                                );

                                fetchProduits();
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
  }
}
