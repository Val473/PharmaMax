import 'package:admin_pharmamax_flutter/screens/auth/session_guard_screen.dart';
import 'package:flutter/material.dart';

/// AUTH
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/otp_screen.dart';

/// PORTAL
import 'screens/portal/admin_portal_screen.dart';

/// DASHBOARD ADMIN
import 'screens/pharmacie/admin_dashboard_screen.dart';

/// CREATE PHARMACY
import 'screens/pharmacie/admin_pharma_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PharmaMaxAdminApp());
}

class PharmaMaxAdminApp extends StatelessWidget {
  const PharmaMaxAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "PharmaMax Admin",
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Arial",
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF27AE60)),
        scaffoldBackgroundColor: const Color(0xFFF5F8F7),
      ),

      /// PAGE DE DÉPART
      initialRoute: "/login",

      routes: {
        /// AUTH
        "/login": (context) => const LoginScreen(),
        "/register": (context) => const RegisterScreen(),
        "/forgot-password": (context) => const ForgotPasswordScreen(),
        "/otp": (context) => const OtpScreen(),

        /// APRÈS LOGIN
        "/portal": (context) => const AdminPortalScreen(),

        /// SI PHARMACIE EXISTE
        "/SessionGuard": (context) =>
            const SessionGuard(child: AdminDashboardScreen()),

        /// SI PHARMACIE EXISTE
        "/dashboard": (context) => const AdminDashboardScreen(),

        /// SI PHARMACIE N'EXISTE PAS
        "/AdminPharma": (context) => const AdminPharmaScreen(),
      },
    );
  }
}
