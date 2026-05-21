import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();

  final password = TextEditingController();

  bool loading = false;
  bool obscure = true;

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Remplissez tous les champs")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final res = await ApiService.post("admin/login.php", {
        "email": email.text.trim(),
        "password": password.text.trim(),
      });

      setState(() => loading = false);

     if (res["success"] == true) {

  await SessionService.saveAdminId(res["admin_id"]);

  Navigator.pushNamed(
    context,
    "/otp",
  );
} else if (res["success"] == true) {
        await SessionService.saveAdminId(res["admin_id"]);

        Navigator.pushNamed(context, "/portal");
      }
    } catch (e) {
      setState(() => loading = false);

      print("LOGIN ERROR => $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    }
  }

  Widget input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? obscure : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    obscure = !obscure;
                  });
                },
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
              )
            : null,
        filled: true,
        fillColor: const Color(0xffF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F8F7),

      body: Center(
        child: Container(
          width: 1100,
          height: 640,

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),

          child: Row(
            children: [
              /// LEFT SIDE
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(45),

                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff0F9D58), Color(0xff16A34A)],
                    ),

                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      bottomLeft: Radius.circular(28),
                    ),
                  ),

                  child:
                   Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 80,
                        ),

                        SizedBox(height: 20),

                        Text(
                          "PharmaMax",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        Text(
                          "Connectez-vous pour gérer votre pharmacie, vos produits, vos réservations et votre stock en toute simplicité avec PharmaMax.",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                   )
                ),
              ),

              /// RIGHT SIDE
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(55),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Connexion",
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff111827),
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Accédez à votre espace administrateur sécurisé.",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),

                      const SizedBox(height: 35),

                      input(
                        controller: email,
                        hint: "Adresse email",
                        icon: Icons.email,
                      ),

                      const SizedBox(height: 18),

                      input(
                        controller: password,
                        hint: "Mot de passe",
                        icon: Icons.lock,
                        isPassword: true,
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/forgot-password");
                          },
                          child: const Text("Mot de passe oublié ?"),
                        ),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: loading ? null : login,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff16A34A),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),

                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "SE CONNECTER",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Pas encore de compte ? "),

                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, "/register");
                            },
                            child: const Text(
                              "Créer un compte",
                              style: TextStyle(
                                color: Color(0xff16A34A),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
