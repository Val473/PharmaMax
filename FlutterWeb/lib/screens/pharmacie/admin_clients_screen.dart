import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_clients_service.dart';

class AdminClientsScreen extends StatefulWidget {
  const AdminClientsScreen({super.key});

  @override
  State<AdminClientsScreen> createState() => _AdminClientsScreenState();
}

class _AdminClientsScreenState extends State<AdminClientsScreen> {
  late Future<Map<String, dynamic>> futureData;

  List<dynamic> allClients = [];
  List<dynamic> filteredClients = [];

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    futureData = DashboardClientsService.getClientsData();
  }

  /// =========================
  /// SEARCH
  /// =========================

  void filterClients(String value) {
    setState(() {
      filteredClients = allClients.where((client) {
        final nom = "${client["nom"]} ${client["prenom"]}".toLowerCase();

        final email = client["email"].toString().toLowerCase();

        return nom.contains(value.toLowerCase()) ||
            email.contains(value.toLowerCase());
      }).toList();
    });
  }

  /// =========================
  /// DETAILS CLIENT
  /// =========================

  Future<void> showClientDetails(int clientId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xff16A34A)),
        );
      },
    );

    final data = await DashboardClientsService.getClientDetails(clientId);

    Navigator.pop(context);

    if (data["success"] != true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(data["message"])));

      return;
    }

    final client = data["client"];
    final stats = data["stats"];
    final historique = data["historique"];

    showDialog(
      context: context,

      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          child: Container(
            width: 520,

            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                /// HEADER
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xff16A34A),

                      child: Text(
                        (client["nom"] ?? "C").toString()[0].toUpperCase(),

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            "${client["nom"] ?? "Client"} ${client["prenom"] ?? ""}",

                            style: const TextStyle(
                              fontSize: 22,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            client["email"] ?? "-",

                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// INFOS
                infoBox(
                  icon: Icons.phone,
                  title: "Téléphone",
                  value: client["telephone"] ?? "-",
                ),

                const SizedBox(height: 12),

                infoBox(
                  icon: Icons.calendar_month,
                  title: "Inscription",
                  value: client["date_created"],
                ),

                const SizedBox(height: 24),

                /// STATS
                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        stats["total_commandes"].toString(),
                        "Commandes",
                        Icons.shopping_cart,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statCard(
                        "${stats["total_depenses"]} FCFA",
                        "Dépenses",
                        Icons.payments,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statCard(stats["vip"], "Statut", Icons.star),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// HISTORIQUE
                const Text(
                  "🛒 Historique commandes",

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 220,

                  child: historique.isEmpty
                      ? const Center(child: Text("Aucune commande"))
                      : ListView.builder(
                          itemCount: historique.length,

                          itemBuilder: (context, index) {
                            final h = historique[index];

                            return historyTile(
                              h["produit"],
                              "x${h["quantity"]}",
                            );
                          },
                        ),
                ),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerRight,

                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    child: const Text("Fermer"),
                  ),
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
    return FutureBuilder(
      future: futureData,

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xff16A34A)),
          );
        }

        final data = snapshot.data!;

        allClients = data["clients"];

        if (searchController.text.isEmpty) {
          filteredClients = allClients;
        }

        final stats = data["stats"];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  "👥 Gestion des clients",

                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                SizedBox(
                  width: 260,
                  height: 45,

                  child: TextField(
                    controller: searchController,

                    onChanged: filterClients,

                    decoration: InputDecoration(
                      hintText: "Rechercher client...",

                      prefixIcon: const Icon(Icons.search),

                      filled: true,

                      fillColor: const Color(0xffF8FAFC),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            /// STATS
            Row(
              children: [
                Expanded(
                  child: statTopCard(
                    "Total Clients",
                    stats["total"].toString(),
                    Icons.people,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: statTopCard(
                    "Nouveaux",
                    stats["new"].toString(),
                    Icons.person_add,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: statTopCard(
                    "Actifs",
                    allClients.length.toString(),
                    Icons.verified_user,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            /// LISTE
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(18),
                ),

                child: ListView.builder(
                  itemCount: filteredClients.length,

                  itemBuilder: (context, index) {
                    final c = filteredClients[index];

                    return clientTile(
                      name: "${c["nom"]} ${c["prenom"]}",

                      email: c["email"],

                      phone: c["telephone"] ?? "-",

                      date: c["date_created"],

                      onView: () {
                        showClientDetails(c["id"]);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// =========================
/// CLIENT TILE
/// =========================

Widget clientTile({
  required String name,
  required String email,
  required String phone,
  required String date,
  required VoidCallback onView,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),

    padding: const EdgeInsets.all(16),

    decoration: BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(18),

      border: Border.all(color: const Color(0xffEEEEEE)),
    ),

    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xff16A34A),

          child: Icon(Icons.person, color: Colors.white),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),

              Text(email),

              Text(phone),
            ],
          ),
        ),

        Text(date),

        const SizedBox(width: 12),

        IconButton(
          onPressed: onView,

          icon: const Icon(Icons.visibility, color: Colors.blue),
        ),
      ],
    ),
  );
}

/// =========================
/// WIDGETS
/// =========================

Widget statTopCard(String title, String value, IconData icon) {
  return Container(
    padding: const EdgeInsets.all(18),

    decoration: BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(18),
    ),

    child: Row(
      children: [
        Icon(icon, color: const Color(0xff16A34A)),

        const SizedBox(width: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              value,

              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            Text(title),
          ],
        ),
      ],
    ),
  );
}

Widget statCard(String value, String label, IconData icon) {
  return Container(
    padding: const EdgeInsets.all(16),

    decoration: BoxDecoration(
      color: const Color(0xffF8FAFC),

      borderRadius: BorderRadius.circular(18),
    ),

    child: Column(
      children: [
        Icon(icon, color: const Color(0xff16A34A)),

        const SizedBox(height: 10),

        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 5),

        Text(label),
      ],
    ),
  );
}

Widget infoBox({
  required IconData icon,
  required String title,
  required String value,
}) {
  return Container(
    padding: const EdgeInsets.all(14),

    decoration: BoxDecoration(
      color: const Color(0xffF8FAFC),

      borderRadius: BorderRadius.circular(16),
    ),

    child: Row(
      children: [
        Icon(icon, color: const Color(0xff16A34A)),

        const SizedBox(width: 12),

        Text("$title : ", style: const TextStyle(fontWeight: FontWeight.bold)),

        Expanded(child: Text(value)),
      ],
    ),
  );
}

Widget historyTile(String produit, String qty) {
  return Container(
    margin: const EdgeInsets.only(bottom: 10),

    padding: const EdgeInsets.all(14),

    decoration: BoxDecoration(
      color: const Color(0xffF8FAFC),

      borderRadius: BorderRadius.circular(14),
    ),

    child: Row(
      children: [
        const Icon(Icons.medication, color: Color(0xff16A34A)),

        const SizedBox(width: 12),

        Expanded(child: Text(produit)),

        Text(
          qty,

          style: const TextStyle(
            color: Colors.green,

            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
