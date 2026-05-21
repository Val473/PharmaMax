import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_garde_service.dart';

class AdminGardeScreen extends StatefulWidget {
  final int pharmacieId;

  const AdminGardeScreen({super.key, required this.pharmacieId});

  @override
  State<AdminGardeScreen> createState() => _AdminGardeScreenState();
}

class _AdminGardeScreenState extends State<AdminGardeScreen> {
  bool loading = true;
  bool isActive = false;
  List planning = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final res = await DashboardGardeService.getGarde(widget.pharmacieId);

      if (res["success"] == true) {
        setState(() {
          isActive = res["data"]["garde"]?["is_active"] == 1;
          planning = res["data"]["planning"] ?? [];
        });
      }
    } catch (e) {
      print("LOAD ERROR: $e");
    }

    setState(() => loading = false);
  }

  Future<void> toggle(bool value) async {
    await DashboardGardeService.toggleGarde(widget.pharmacieId, value);
    setState(() => isActive = value);
  }

  Future<void> edit(Map item) async {
    final open = TextEditingController(text: item["heure_ouverture"]);
    final close = TextEditingController(text: item["heure_fermeture"]);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item["jour"]), // ENUM OK
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: open),
            TextField(controller: close),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DashboardGardeService.updatePlanning(
                item["id"],
                open.text,
                close.text,
              );

              Navigator.pop(context);
              load();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> openConfig() async {
    String selectedDay = "Lundi";

    final open = TextEditingController(text: "08:00");
    final close = TextEditingController(text: "20:00");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter planning"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedDay,
              items:
                  const [
                    "Lundi",
                    "Mardi",
                    "Mercredi",
                    "Jeudi",
                    "Vendredi",
                    "Samedi",
                    "Dimanche",
                  ].map((day) {
                    return DropdownMenuItem(value: day, child: Text(day));
                  }).toList(),

              onChanged: (val) {
                selectedDay = val!;
              },
            ),

            const SizedBox(height: 10),

            TextField(
              controller: open,
              decoration: const InputDecoration(labelText: "Heure ouverture"),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: close,
              decoration: const InputDecoration(labelText: "Heure fermeture"),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),

          ElevatedButton(
            onPressed: () async {
              // 🔴 Vérifie si le jour existe déjà
              final alreadyExists = planning.any(
                (p) => p["jour"] == selectedDay,
              );

              if (alreadyExists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$selectedDay existe déjà dans le planning"),
                  ),
                );

                return;
              }

              // 🔴 récupérer garde_id
              final gardeId = planning.isNotEmpty
                  ? planning[0]["garde_id"]
                  : null;

              if (gardeId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Aucune garde active")),
                );

                return;
              }

              // 🟢 insertion API
              final res = await DashboardGardeService.createPlanning(
                gardeId,
                selectedDay,
                open.text,
                close.text,
              );

              if (res["success"] == true) {
                // 🟢 ajout direct dans la liste locale
                setState(() {
                  planning.add({
                    "id": res["id"] ?? 0,
                    "garde_id": gardeId,
                    "jour": selectedDay,
                    "heure_ouverture": open.text,
                    "heure_fermeture": close.text,
                  });
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Planning ajouté")),
                );
              }
            },
            child: const Text("Ajouter"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(title: const Text("Garde Pharmacie"), elevation: 0),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🟢 CARD STATUS (fusionnée ici)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Pharmacie de garde",
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isActive ? "ACTIVE" : "INACTIVE",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isActive ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),

                        Switch(value: isActive, onChanged: toggle),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: openConfig,
                      icon: const Icon(Icons.add),
                      label: const Text("Ajouter planning"),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 📋 LIST PLANNING (simple simulation style)
                  Expanded(
                    child: ListView.builder(
                      itemCount: planning.length,
                      itemBuilder: (context, index) {
                        final p = planning[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 📅 JOUR (ENUM OK)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p["jour"],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    "${p["heure_ouverture"] ?? "--"} - ${p["heure_fermeture"] ?? "--"}",
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),

                              // ✏️ EDIT
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => edit(p),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
