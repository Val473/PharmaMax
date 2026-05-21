import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ForgotPasswordScreen
    extends StatefulWidget {
  const ForgotPasswordScreen(
      {super.key});

  @override
  State<ForgotPasswordScreen>
      createState() =>
          _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<
        ForgotPasswordScreen> {
  final email =
      TextEditingController();

  bool loading = false;

  Future<void> reset() async {
    if (email.text.isEmpty) return;

    setState(() => loading = true);

    try {
      final res = await ApiService.post(
        "admin/forgot_password.php",
        {
          "email":
              email.text.trim(),
        },
      );

      setState(() => loading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text(res["message"]),
        ),
      );
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(
              0xffF5F8F7),

      body: Center(
        child: Container(
          width: 520,
          padding:
              const EdgeInsets
                  .all(40),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius
                    .circular(
                        24),
            boxShadow: [
              BoxShadow(
                color: Colors
                    .black12,
                blurRadius: 20,
              )
            ],
          ),

          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [

              const Icon(
                Icons.lock_reset,
                size: 55,
                color: Color(
                    0xff16A34A),
              ),

              const SizedBox(
                  height:
                      20),

              const Text(
                "Mot de passe oublié",
                style:
                    TextStyle(
                  fontSize:
                      26,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                  height:
                      10),

              const Text(
                "Entrez votre email pour recevoir un lien ou code de réinitialisation.",
                textAlign:
                    TextAlign.center,
                style:
                    TextStyle(
                  color:
                      Colors.grey,
                ),
              ),

              const SizedBox(
                  height:
                      28),

              TextField(
                controller:
                    email,
                decoration:
                    InputDecoration(
                  hintText:
                      "Votre email",
                  prefixIcon:
                      const Icon(
                          Icons.mail),
                  filled: true,
                  fillColor:
                      Colors.white,
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            14),
                  ),
                ),
              ),

              const SizedBox(
                  height:
                      24),

              SizedBox(
                width: double
                    .infinity,
                height: 52,
                child:
                    ElevatedButton(
                  onPressed:
                      loading
                          ? null
                          : reset,
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(
                            0xff16A34A),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                              14),
                    ),
                  ),
                  child:
                      loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "ENVOYER",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                ),
              ),

              const SizedBox(
                  height:
                      14),

              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    "/login",
                  );
                },
                child:
                    const Text(
                  "Retour connexion",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}