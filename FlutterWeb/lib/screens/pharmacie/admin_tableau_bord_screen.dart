import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_stock_service.dart';
import '../../services/dashboard/dashboard_tableau_bord_service.dart';
import '../../services/session_service.dart';
import 'admin_notifications_screen.dart';
import 'admin_profile_screen.dart';

PreferredSizeWidget buildAppBar(
  BuildContext context,
  Map<String, dynamic> data,
) {
  final pharmacy = data["pharmacy"] ?? {};
  final admin = data["admin"] ?? {};

  return AppBar(
    backgroundColor: Colors.white,
    elevation: 0,

    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          pharmacy["nom"] ?? "PharmaMax",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          admin["nom"] ?? "Admin",
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    ),

    actions: [
      /// 🔔 NOTIFICATION
      Stack(
        children: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminNotificationsScreen(),
                ),
              );
            },
          ),

          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Text(
                "3",
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),

      const SizedBox(width: 10),

      /// 👤 PROFIL
      InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminProfileScreen()),
          );
        },

        child: CircleAvatar(
          backgroundColor: const Color(0xff16A34A),

          child: Text(
            (admin["nom"] ?? "A")[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),

      const SizedBox(width: 16),
    ],
  );
}

class AdminTableauBordScreen extends StatefulWidget {
  final Function(int) onChangePage;
  const AdminTableauBordScreen({super.key, required this.onChangePage});

  @override
  State<AdminTableauBordScreen> createState() => _AdminTableauBordScreenState();
}

class _AdminTableauBordScreenState extends State<AdminTableauBordScreen> {
  bool loading = true;

  int adminId = 0;

  Map<String, dynamic> stats = {};
  List activites = [];
  List populaires = [];
  List alertes = [];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() => loading = true);

    try {
      adminId = await SessionService.getAdminId() ?? 0;

      final res = await DashboardTableauBordService.getDashboard(adminId);

      if (res["success"] == true) {
        setState(() {
          stats = res["stats"] ?? {};
          activites = res["activites"] ?? [];
          populaires = res["populaires"] ?? [];
          alertes = res["alertes"] ?? [];
          loading = false;
        });
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xff16A34A)),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// =========================
          /// WELCOME
          /// =========================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff16A34A), Color(0xff22C55E)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bienvenue sur PharmaMax 👋",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Pilotez votre pharmacie en temps réel.",
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.6,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// =========================
          /// KPI CARDS (DYNAMIQUE)
          /// =========================
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.8,
            children: [
              DashboardCard(
                title: "Produits",
                value: "${stats["produits"] ?? 0}",
                icon: Icons.medication,
              ),
              DashboardCard(
                title: "Stock faible",
                value: "${stats["stock_faible"] ?? 0}",
                icon: Icons.warning_amber,
              ),
              DashboardCard(
                title: "Commandes",
                value: "${stats["commandes"] ?? 0}",
                icon: Icons.shopping_cart,
              ),
              DashboardCard(
                title: "Clients",
                value: "${stats["clients"] ?? 0}",
                icon: Icons.people,
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// =========================
          /// BODY
          /// =========================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// LEFT
              Expanded(
                flex: 7,
                child: Column(
                  children: [
                    sectionCard(
                      title: "Activité récente",
                      child: Column(
                        children: activites.isEmpty
                            ? [const Text("Aucune activité")]
                            : activites.map((a) {
                                return ActivityTile(
                                  icon: Icons.history,
                                  text: "${a["nom"]} ajouté",
                                );
                              }).toList(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    sectionCard(
                      title: "Alertes stock",
                      child: FutureBuilder(
                        future: DashboardStockService.getStockAlerts(adminId),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final alerts = snapshot.data!;

                          if (alerts.isEmpty) {
                            return const Text("Aucune alerte stock");
                          }

                          return Column(
                            children: alerts.map((a) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.warning,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        "${a['nom']} (Stock: ${a['quantity']})",
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              /// RIGHT
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    sectionCard(
                      title: "Actions rapides",
                      child: Column(
                        children: [
                          quickButton(Icons.add, "Ajouter produit", () {
                            widget.onChangePage(2);
                          }),

                          const SizedBox(height: 12),

                          quickButton(Icons.inventory, "Mettre stock", () {
                            widget.onChangePage(4);
                          }),

                          const SizedBox(height: 12),

                          quickButton(Icons.list_alt, "Voir commandes", () {
                            widget.onChangePage(5);
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// =========================
  /// WIDGETS UI (IDENTIQUES)
  /// =========================

  Widget sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget quickButton(IconData icon, String text, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(text),
      ),
    );
  }
}

/// =======================
/// KPI CARD
/// =======================
class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xff16A34A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xff16A34A)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const ActivityTile({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xff16A34A)),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class AlertTile extends StatelessWidget {
  final String text;

  const AlertTile({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class ProductLine extends StatelessWidget {
  final String name;
  final String qty;

  const ProductLine({super.key, required this.name, required this.qty});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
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
}
