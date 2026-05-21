import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {
  final nom =
      TextEditingController();

  final email =
      TextEditingController();

  final password =
      TextEditingController();

  final confirm =
      TextEditingController();

  bool loading = false;
  bool obscure = true;

  Future<void> register() async {
    if (nom.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.trim().isEmpty ||
        confirm.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Remplissez tous les champs",
          ),
        ),
      );
      return;
    }

    if (password.text.trim() !=
        confirm.text.trim()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Les mots de passe ne correspondent pas",
          ),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final res = await ApiService.post(
        "admin/register.php",
        {
          "nom": nom.text.trim(),
          "email":
              email.text.trim(),
          "password":
              password.text.trim(),
        },
      );

      setState(() => loading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            res["message"] ??
                "Compte créé",
          ),
        ),
      );

      if (res["success"] == true) {
        Navigator.pushReplacementNamed(
          context,
          "/login",
        );
      }
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Erreur serveur",
          ),
        ),
      );
    }
  }

  Widget input({
    required TextEditingController
        controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText:
          isPassword
              ? obscure
              : false,
      decoration:
          InputDecoration(
        hintText: hint,
        prefixIcon:
            Icon(icon),
        suffixIcon:
            isPassword
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        obscure =
                            !obscure;
                      });
                    },
                    icon: Icon(
                      obscure
                          ? Icons
                              .visibility_off
                          : Icons
                              .visibility,
                    ),
                  )
                : null,
        filled: true,
        fillColor:
            const Color(
                0xffF8FAFC),
        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
                  14),
          borderSide:
              BorderSide.none,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nom.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(
              0xffF5F8F7),

      body: Center(
        child: Container(
          width: 1100,
          height: 680,

          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius
                    .circular(
                        28),
            boxShadow: [
              BoxShadow(
                color: Colors
                    .black12,
                blurRadius: 30,
                offset:
                    const Offset(
                        0, 10),
              )
            ],
          ),

          child: Row(
            children: [

              /// LEFT SIDE
              Expanded(
                flex: 5,
                child: Container(
                  padding:
                      const EdgeInsets
                          .all(45),

                  decoration:
                      const BoxDecoration(
                    gradient:
                        LinearGradient(
                      begin: Alignment
                          .topLeft,
                      end: Alignment
                          .bottomRight,
                      colors: [
                        Color(
                            0xff0F9D58),
                        Color(
                            0xff16A34A),
                      ],
                    ),

                    borderRadius:
                        BorderRadius.only(
                      topLeft:
                          Radius.circular(
                              28),
                      bottomLeft:
                          Radius.circular(
                              28),
                    ),
                  ),

                  child: 
                  Center(
                    child: 
                    Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: const [

                      Icon(
                        Icons
                            .local_pharmacy,
                        color: Colors
                            .white,
                        size: 65,
                      ),

                      SizedBox(
                          height:
                              25),

                      Text(
                        "Créer un compte",
                        style:
                            TextStyle(
                          color: Colors
                              .white,
                          fontSize:
                              34,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      SizedBox(
                          height:
                              12),

                      Text(
                        "Rejoignez PharmaMax et commencez à gérer votre pharmacie avec un espace administrateur premium.",
                        style:
                            TextStyle(
                          color: Colors
                              .white70,
                          fontSize:
                              16,
                          height:
                              1.7,
                        ),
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
                  padding:
                      const EdgeInsets
                          .all(55),

                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      const Text(
                        "Inscription",
                        style:
                            TextStyle(
                          fontSize:
                              34,
                          fontWeight:
                              FontWeight
                                  .bold,
                          color: Color(
                              0xff111827),
                        ),
                      ),

                      const SizedBox(
                          height:
                              8),

                      const Text(
                        "Créez votre compte administrateur.",
                        style:
                            TextStyle(
                          color: Colors
                              .grey,
                          fontSize:
                              15,
                        ),
                      ),

                      const SizedBox(
                          height:
                              20),

                      input(
                        controller:
                            nom,
                        hint:
                            "Nom complet",
                        icon:
                            Icons.person,
                      ),

                      const SizedBox(
                          height:
                              18),

                      input(
                        controller:
                            email,
                        hint:
                            "Adresse email",
                        icon:
                            Icons.email,
                      ),

                      const SizedBox(
                          height:
                              18),

                      input(
                        controller:
                            password,
                        hint:
                            "Mot de passe",
                        icon:
                            Icons.lock,
                        isPassword:
                            true,
                      ),

                      const SizedBox(
                          height:
                              18),

                      input(
                        controller:
                            confirm,
                        hint:
                            "Confirmer mot de passe",
                        icon:
                            Icons.lock_outline,
                        isPassword:
                            true,
                      ),

                      const SizedBox(
                          height:
                              20),

                      SizedBox(
                        width: double
                            .infinity,
                        height: 40,

                        child:
                            ElevatedButton(
                          onPressed:
                              loading
                                  ? null
                                  : register,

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
                                      color:
                                          Colors.white,
                                    )
                                  : const Text(
                                      "CRÉER MON COMPTE",
                                      style:
                                          TextStyle(
                                        color:
                                            Colors.white,
                                        fontWeight:
                                            FontWeight.bold,
                                        fontSize:
                                            15,
                                      ),
                                    ),
                        ),
                      ),

                      const SizedBox(
                          height:
                              15),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                        children: [

                          const Text(
                            "Déjà un compte ? ",
                          ),

                          TextButton(
                            onPressed:
                                () {
                              Navigator.pushReplacementNamed(
                                context,
                                "/login",
                              );
                            },
                            child:
                                const Text(
                              "Se connecter",
                              style:
                                  TextStyle(
                                color: Color(
                                    0xff16A34A),
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      )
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