import 'package:flutter/material.dart';

// SCREENS

import 'package:flutter_test_1/screens/home_screen.dart';
import 'package:flutter_test_1/screens/notifications/notification_screen.dart';
import 'package:flutter_test_1/screens/ordonnances/scanner_screen.dart';
import 'package:flutter_test_1/screens/pharmacies/pharmacies_garde_screen.dart';
import 'package:flutter_test_1/screens/produits/produit_list_screen.dart';
import 'package:flutter_test_1/screens/pharmacies/pharmacie_list_screen.dart';
import 'package:flutter_test_1/screens/pharmacie/admin_screen.dart';
import 'package:flutter_test_1/screens/pharmacie/admin_produits.dart';
import 'package:flutter_test_1/screens/pharmacie/admin_reservations.dart';
import 'package:flutter_test_1/screens/pharmacie/admin_stock.dart';
import 'package:flutter_test_1/screens/pharmacie/admin_garde.dart';
import 'package:flutter_test_1/screens/favoris/favoris_screen.dart';
import 'package:flutter_test_1/screens/profile_screen.dart';
import 'package:flutter_test_1/screens/reservations/reservation_screen.dart';

import 'package:flutter_test_1/screens/settings_screen.dart';

void main() {
  runApp(PharmaMaxApp());
}

class PharmaMaxApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PharmaMax',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        primaryColor: Color(0xFF27AE60),
        scaffoldBackgroundColor: Color(0xFFF8F9FA),
      ),

      // HOME
      home: HomeScreen(),
      //home: AdminScreen(),

      // ROUTES PROPRES (IMPORTANT)
      routes: {
        //appbar
        '/settings': (context) => SettingsScreen(),
        '/notification': (context) => NotificationScreen(),
        '/profile': (context) => ProfileScreen(),

        '/home': (context) => HomeScreen(),

        '/produits': (context) => ProduitsScreen(),
        '/pharmacies': (context) => PharmaciesScreen(),
        '/favoris': (context) => FavorisScreen(),
        '/garde': (context) => PharmaciesGardeScreen(),
        '/scanner': (context) => ScannerScreen(),
         
        // ADMIN
        '/admin': (context) => AdminScreen(),

        '/admin_produits': (context) => AdminProduits(adminId: 1),
        '/admin_stock': (context) => AdminStock(),
        '/admin_reservations': (context) => AdminReservations(),
        '/admin_garde': (context) => AdminGarde(),

        // PRODUITS - RESERVER
        '/reservations': (context) => ReservationsScreen(),

       

        
      },
    );
  }
}