import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final code = TextEditingController();

  bool loading = false;
  bool resendLoading = false;

  int? adminId;

  @override
  void initState() {
    super.initState();
    initAdmin();
  }

  Future<void> initAdmin() async {
    adminId = await SessionService.getAdminId();

    if (adminId == null) {
      print("❌ ADMIN NULL → session perdue");
    }

    setState(() {});
  }

  Future<void> verifyOtp() async {
    if (code.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Entrez le code OTP")));
      return;
    }

    setState(() => loading = true);

    try {
      final res = await ApiService.post("admin/verify_otp.php", {
        "admin_id": adminId,
        "code": code.text.trim(),
      });

      if (res["success"] == true) {
        await SessionService.saveAdminId(adminId!);

        Navigator.pushReplacementNamed(context, "/portal");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res["message"] ?? "Code invalide")),
        );
      }
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Erreur serveur")));
    }
  }

  Future<void> resendCode() async {
    setState(() => resendLoading = true);

    try {
      final res = await ApiService.post("admin/resend_otp.php", {
        "admin_id": adminId,
      });

      setState(() => resendLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res["message"] ?? "Code renvoyé")));
    } catch (e) {
      setState(() => resendLoading = false);
    }
  }

  Widget otpField() {
    return TextField(
      controller: code,
      maxLength: 6,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 26,
        letterSpacing: 8,
        fontWeight: FontWeight.bold,
      ),
      decoration: InputDecoration(
        counterText: "",
        hintText: "000000",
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
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F8F7),

      body: Center(
        child: Container(
          width: 1050,
          height: 620,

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
                          Icons.verified_user,
                          color: Colors.white,
                          size: 75,
                        ),

                        SizedBox(height: 25),

                        Text(
                           "Vérification sécurisée",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 12),

                        Text(
                          "Un code de connexion a été envoyé à votre adresse email.",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                        "Code OTP",
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Entrez le code à 6 chiffres reçu par email.",
                        style: TextStyle(color: Colors.grey),
                      ),

                      const SizedBox(height: 35),

                      otpField(),

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: loading ? null : verifyOtp,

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
                                  "VÉRIFIER",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Center(
                        child: TextButton(
                          onPressed: resendLoading ? null : resendCode,
                          child: Text(
                            resendLoading ? "Envoi..." : "Renvoyer le code",
                          ),
                        ),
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
