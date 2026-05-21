import 'package:flutter/material.dart';

import '../../services/admin_data_service.dart';
import '../../services/session_service.dart';
import 'admin_garde_screen.dart';

/// IMPORT ECRANS
import 'admin_tableau_bord_screen.dart';
import 'admin_pharma_screen.dart';
import 'admin_produits_screen.dart';
import 'admin_mes_produits_screen.dart';
import 'admin_stock_screen.dart';
import 'admin_reservations_screen.dart';
import 'admin_clients_screen.dart';
import 'admin_statistiques_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_parametres_screen.dart';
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

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool loading = true;
  int index = 0;

  int? adminId;
  @override
  void initState() {
    super.initState();
    
    initDashboard();
  }





  Future<void> initDashboard() async {
    final ok = await AdminDataService.loadAdminData();

    if (!ok) {
      Navigator.pushReplacementNamed(context, "/login");

      return;
    }

    if (AdminDataService.pharmacy == null) {
      Navigator.pushReplacementNamed(context, "/portal");

      return;
    }

    setState(() {
      loading = false;
    });
  }

  

  Future<void> loadAdmin() async {
    adminId = await SessionService.getAdminId();
    setState(() {});
  }

  

  late final List<Widget> pages = [
    AdminTableauBordScreen(
      onChangePage: (i) {
        setState(() {
          index = i;
        });
      },
    ),

    const AdminPharmaScreen(), // 1

    AdminProduitsScreen(adminId: AdminDataService.adminId ?? 0), // 2

    const AdminMesProduitsScreen(), // 3

    const AdminStockScreen(), // 4

    const AdminReservationsScreen(), // 5

    const AdminClientsScreen(), // 6

    const AdminStatistiquesScreen(), // 7

    const AdminNotificationsScreen(), // 8

    const AdminParametresScreen(), // 9

    const AdminProfileScreen(), // 10

    AdminGardeScreen(pharmacieId: AdminDataService.pharmacy?["id"] ?? 0), // 11
  ];

  final List<String> titles = [
    "Tableau de bord",
    "Ma pharmacie",
    "Produits",
    "Mes produits",
    "Gestion stock",
    "Réservations",
    "Clients",
    "Statistiques",
    "Notifications",
    "Paramètres",
    "Profil",
    "Garde",
  ];

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pharmacy = AdminDataService.pharmacy;

    final profile = AdminDataService.profile;

    return Scaffold(
      backgroundColor: const Color(0xffF4F7F6),

      body: Row(
        children: [
          /// ==============================
          /// SIDEBAR
          /// ==============================
          Container(
            width: 270,
            color: const Color(0xff16A34A),

            child: Column(
              children: [
                const SizedBox(height: 28),

                const Icon(Icons.local_pharmacy, color: Colors.white, size: 52),

                const SizedBox(height: 12),

                Text(
                  pharmacy?["nom"] ?? "PharmaMax",

                  style: const TextStyle(
                    color: Colors.white,

                    fontSize: 28,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  pharmacy?["ville"] ?? "Admin Web Panel",

                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 30),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        menu(Icons.dashboard, "Tableau de bord", 0),
                        menu(Icons.store, "Ma pharmacie", 1),
                        menu(Icons.add_box, "Produits", 2),
                        menu(Icons.medication, "Mes produits", 3),
                        menu(Icons.inventory, "Gestion stock", 4),
                        menu(Icons.shopping_cart, "Réservations", 5),
                        menu(Icons.people, "Clients", 6),
                        menu(Icons.bar_chart, "Statistiques", 7),
                        menu(Icons.notifications, "Notifications", 8),
                        menu(Icons.settings, "Paramètres", 9),
                        menu(Icons.person, "Profil", 10),
                        menu(Icons.local_hospital, "Garde", 11),

                        const SizedBox(height: 14),

                        logoutButton(),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// ==============================
          /// CONTENT
          /// ==============================
          Expanded(
            child: Column(
              children: [
                /// HEADER PREMIUM
                Container(
                  height: 78,
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x11000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      /// TITLE
                      Expanded(
                        child: Text(
                          titles[index],
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      /// SEARCH
                      Container(
                        width: 260,
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 14),

                        decoration: BoxDecoration(
                          color: const Color(0xffF4F7F6),
                          borderRadius: BorderRadius.circular(14),
                        ),

                        child: const Row(),
                      ),

                      const SizedBox(width: 18),

                      /// BELL
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xffF4F7F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.notifications_none),
                      ),

                      const SizedBox(width: 15),

                      /// AVATAR
                      CircleAvatar(
                        radius: 22,

                        backgroundColor: const Color(0xff16A34A),

                        child: Text(
                          (profile?["nom"] ?? "A")[0].toUpperCase(),

                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// BODY
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    child: pages[index],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// MENU ITEM
  Widget menu(IconData icon, String title, int i) {
    final selected = index == i;

    return InkWell(
      onTap: () {
        setState(() => index = i);
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),

        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),

        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xff16A34A) : Colors.white,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: selected ? const Color(0xff16A34A) : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// LOGOUT
  Widget logoutButton() {
    return InkWell(
      onTap: () {
        Navigator.pushReplacementNamed(context, "/login");
      },

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),

        child: const Row(
          children: [
            Icon(Icons.logout, color: Colors.white),
            SizedBox(width: 12),
            Text(
              "Déconnexion",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
