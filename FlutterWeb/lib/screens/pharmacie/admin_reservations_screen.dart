import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_commande_service.dart';
import '../../services/dashboard/dashboard_facture_pdf_service.dart';
import '../../services/dashboard/dashboard_facture_service.dart';
import '../../services/dashboard/dashboard_stock_service.dart';

class AdminReservationsScreen extends StatefulWidget {
  const AdminReservationsScreen({super.key});

  @override
  State<AdminReservationsScreen> createState() =>
      _AdminReservationsScreenState();
}

class _AdminReservationsScreenState extends State<AdminReservationsScreen> {
  bool loading = false;

  List<dynamic> commandes = [];

  @override
  void initState() {
    super.initState();
    fetchCommandes();
  }

  Future<void> fetchCommandes() async {
    setState(() => loading = true);

    final data = await DashboardCommandeService.getCommandes(1);

    setState(() {
      commandes = data;
      loading = false;
    });
  }

  Future<void> confirmer(int id) async {
    final res = await DashboardCommandeService.confirmCommande(id);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(res["message"])));

    fetchCommandes();
  }

  Future<void> annuler(int id) async {
    final res = await DashboardCommandeService.cancelCommande(id);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(res["message"])));

    fetchCommandes();
  }

  void showCommandeDetails(int commandeId) async {
    final details = await DashboardCommandeService.getDetails(commandeId);

    double total = 0;

    for (var item in details) {
      total += (item["prix"] * item["quantity"]);
    }

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: 600,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "📦 Détails de la commande",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                details.isEmpty
                    ? const Text("Aucun produit")
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: details.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final d = details[index];

                          final lineTotal = d["prix"] * d["quantity"];

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  d["nom"],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Text("${d["quantity"]}"),

                              Text("${d["prix"]} FCFA"),

                              Text(
                                "$lineTotal FCFA",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "TOTAL",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      Text(
                        "$total FCFA",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Fermer"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showFacture(int commandeId) async {
    final data = await DashboardFactureService.getFacture(commandeId);

    if (data["success"] != true) return;

    final commande = data["commande"];
    final produits = data["produits"];
    final total = data["total"];

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: 650,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "🧾 FACTURE",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text("Pharmacie: ${commande["pharmacie_nom"]}"),

                Text("Client: ${commande["prenom"]} ${commande["nom"]}"),

                const Divider(),

                ListView.separated(
                  shrinkWrap: true,
                  itemCount: produits.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final p = produits[index];

                    final lineTotal = p["quantity"] * p["prix"];

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p["nom"]),

                        Text("${p["quantity"]}"),

                        Text("${p["prix"]} FCFA"),

                        Text(
                          "$lineTotal FCFA",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const Divider(),

                Text(
                  "TOTAL : $total FCFA",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 15),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.download),
                  label: const Text("Fermer"),
                ),

                ElevatedButton.icon(
                  onPressed: () {
                    FacturePdfService.generateAndDownload(
                      commande: commande,
                      produits: produits,
                      total: total.toDouble(),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Télécharger PDF"),
                ),
              ],
            ),
          ),
        );
      },
    );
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
                  "🛒 Réservations / Commandes",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: commandes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final r = commandes[index];

                    Color statusColor;

                    if (r["status"] == "Confirmée") {
                      statusColor = Colors.green;
                    } else if (r["status"] == "Annulée") {
                      statusColor = Colors.red;
                    } else {
                      statusColor = Colors.orange;
                    }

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${r["prenom"]} ${r["nom"]}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text("Commande #${r["id"]}"),
                          Text("Total: ${r["total"]} FCFA"),

                          const SizedBox(height: 10),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              r["status"].toString().toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await DashboardStockService.updateStockCommande(
                                      commandeId: r["id"],
                                      action: "confirm",
                                    );

                                    setState(() {
                                      r["statut"] = "confirmée";
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  child: const Text("Confirmer"),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await DashboardStockService.updateStockCommande(
                                      commandeId: r["id"],
                                      action: "cancel",
                                    );

                                    setState(() {
                                      r["statut"] = "refusée";
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: const Text("Annuler"),
                                ),
                              ),

                              const SizedBox(width: 10),

                              TextButton.icon(
                                onPressed: () {
                                  showCommandeDetails(r["id"]);
                                },
                                icon: const Icon(Icons.visibility),
                                label: const Text("Détails"),
                              ),

                              const SizedBox(width: 10),

                              IconButton(
                                icon: const Icon(Icons.receipt_long),
                                onPressed: () {
                                  showFacture(r["id"]);
                                },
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
