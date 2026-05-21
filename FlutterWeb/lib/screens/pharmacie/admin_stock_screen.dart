import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_stock_service.dart';

class AdminStockScreen extends StatefulWidget {
  const AdminStockScreen({super.key});

  @override
  State<AdminStockScreen> createState() => _AdminStockScreenState();
}

class _AdminStockScreenState extends State<AdminStockScreen> {
  @override
  void initState() {
    super.initState();

    fetchStocks();
  }

  Future<void> fetchStocks() async {
    setState(() => loading = true);

    final data = await DashboardStockService.getStocks(1);

    setState(() {
      stock = data;

      loading = false;
    });
  }

  void showHistorique(int produitId, String produitNom) async {
    final historique = await DashboardStockService.getHistorique(produitId);

    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: Text("Historique • $produitNom"),

          content: SizedBox(
            width: 500,
            height: 450,

            child: historique.isEmpty
                ? const Center(child: Text("Aucun mouvement"))
                : ListView.separated(
                    itemCount: historique.length,

                    separatorBuilder: (_, __) => const Divider(),

                    itemBuilder: (context, index) {
                      final h = historique[index];

                      final isEntree = h["type"] == "entree";

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Container(
                            width: 42,
                            height: 42,

                            decoration: BoxDecoration(
                              color: isEntree
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),

                              shape: BoxShape.circle,
                            ),

                            child: Icon(
                              isEntree ? Icons.add : Icons.remove,

                              color: isEntree ? Colors.green : Colors.red,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  isEntree ? "Entrée stock" : "Sortie stock",

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(h["motif"] ?? ""),

                                const SizedBox(height: 4),

                                Text(
                                  h["created_at"],

                                  style: const TextStyle(
                                    color: Colors.grey,

                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            "${h["quantity"]}",

                            style: TextStyle(
                              fontWeight: FontWeight.bold,

                              color: isEntree ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Fermer"),
            ),
          ],
        );
      },
    );
  }

  void showStockModal({required int produitId, required bool isAdd}) {
    final quantity = TextEditingController();

    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          title: Text(isAdd ? "Ajouter stock" : "Retirer stock"),

          content: TextField(
            controller: quantity,

            keyboardType: TextInputType.number,

            decoration: const InputDecoration(labelText: "Quantité"),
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
                final qty = int.tryParse(quantity.text) ?? 0;

                Map<String, dynamic> res;

                if (isAdd) {
                  res = await DashboardStockService.addStock(
                    produitId: produitId,

                    quantity: qty,
                  );
                } else {
                  res = await DashboardStockService.removeStock(
                    produitId: produitId,

                    quantity: qty,
                  );
                }

                Navigator.pop(context);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(res["message"])));

                fetchStocks();
              },

              child: const Text("Valider"),
            ),
          ],
        );
      },
    );
  }

  bool loading = false;

  List<dynamic> stock = [];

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
                  "📉 Gestion du stock",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: stock.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final s = stock[index];

                    final bool alert = s["stock"] <= 5;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: alert ? Border.all(color: Colors.red) : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s["nom"],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "Stock minimum: 5",
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),

                          Column(
                            children: [
                              Text(
                                "${s["stock"]}",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: alert ? Colors.red : Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (s["stock"] > 0) {
                                        showStockModal(
                                          produitId: s["id"],
                                          isAdd: false,
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.remove),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      showStockModal(
                                        produitId: s["id"],
                                        isAdd: true,
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                  ),

                                  IconButton(
                                    onPressed: () {
                                      showHistorique(s["id"], s["nom"]);
                                    },

                                    icon: const Icon(Icons.history),
                                  ),
                                ],
                              ),
                            ],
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
