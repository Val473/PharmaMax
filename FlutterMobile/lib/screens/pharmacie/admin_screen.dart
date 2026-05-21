import 'package:flutter/material.dart';
import 'admin_home.dart';
import 'admin_produits.dart';
import 'admin_stock.dart';
import 'admin_reservations.dart';
import 'admin_garde.dart';
import 'admin_mes_produits.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int index = 0;

  late final List<Widget> pages = [
  AdminHome(),
  AdminProduits(adminId: 1), 
  AdminMesProduits(),
  AdminStock(),
  AdminReservations(),
  AdminGarde(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Espace Pharmacie"),
        backgroundColor: const Color(0xFF27AE60),
      ),

      // 🔥 SIMPLE ET PROPRE
      body: pages[index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        selectedItemColor: const Color.fromARGB(255, 75, 9, 114),
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => index = i),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: "Infos",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Produits",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Mes Produits",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: "Stock",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: "Commandes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_hospital),
            label: "Garde",
          ),
        ],
      ),
    );
  }
}