import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/session_service.dart';

class AdminPharmaScreen extends StatefulWidget {
  const AdminPharmaScreen({super.key});

  @override
  State<AdminPharmaScreen> createState() =>
      _AdminPharmaScreenState();
}

class _AdminPharmaScreenState
    extends State<AdminPharmaScreen> {

  final _formKey = GlobalKey<FormState>();

  final nom = TextEditingController();
  final adresse = TextEditingController();
  final ville = TextEditingController();
  final telephone = TextEditingController();
  final email = TextEditingController();
  final latitude = TextEditingController();
  final longitude = TextEditingController();

  int? adminId;

  bool garde = false;

  bool loading = true;

  bool saving = false;

  /// 🔥 pharmacie existe ?
  bool pharmacieCreee = false;

  /// ===================================================
  /// INIT
  /// ===================================================

  @override
  void initState() {
    super.initState();

    initAdmin();
  }

  /// ===================================================
  /// INIT ADMIN
  /// ===================================================

  Future<void> initAdmin() async {

    try {

      adminId =
          await SessionService.getAdminId();

      print("ADMIN CONNECTÉ => $adminId");

      if (adminId == null) {

        setState(() {
          loading = false;
        });

        return;
      }

      await checkPharmacie();

    } catch (e) {

      print("INIT ADMIN ERROR => $e");
    }

    setState(() {
      loading = false;
    });
  }

  /// ===================================================
  /// CHECK PHARMACY
  /// ===================================================

  Future<void> checkPharmacie() async {

    if (adminId == null) return;

    try {

      final res =
          await ApiService.myPharmacy(
        adminId!,
      );

      print("CHECK PHARMACY => $res");

      setState(() {

        pharmacieCreee =

            res["has_pharmacy"] == true ||

            res["has_pharmacy"] == 1 ||

            res["has_pharmacy"] == "1";
      });

    } catch (e) {

      print("CHECK PHARMA ERROR => $e");

      setState(() {

        pharmacieCreee = false;
      });
    }
  }

  /// ===================================================
  /// CREATE PHARMACY
  /// ===================================================

  Future<void> enregistrer() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (adminId == null) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Admin non connecté",
          ),
        ),
      );

      return;
    }

    setState(() {
      saving = true;
    });

    try {

      final res =
          await ApiService.createPharmacy({

        "nom":
            nom.text.trim(),

        "adresse":
            adresse.text.trim(),

        "ville":
            ville.text.trim(),

        "telephone":
            telephone.text.trim(),

        "email":
            email.text.trim(),

        "latitude":
            latitude.text.trim(),

        "longitude":
            longitude.text.trim(),

        "admin_id":
            adminId.toString(),

        "proprietaire":
            adminId.toString(),

        "is_garde":
            garde ? "1" : "0",
      });

      print("CREATE PHARMA => $res");

      if (res["success"] == true) {

        setState(() {

          /// ✅ PHARMACIE EXISTE MAINTENANT
          pharmacieCreee = true;
        });

        /// ✅ VIDE LE FORMULAIRE
        nom.clear();
        adresse.clear();
        ville.clear();
        telephone.clear();
        email.clear();
        latitude.clear();
        longitude.clear();

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              res["message"] ??
              "Pharmacie enregistrée avec succès",
            ),
          ),
        );

      } else {

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              res["message"] ??
              "Erreur inconnue",
            ),
          ),
        );
      }

    } catch (e) {

      print("CREATE ERROR => $e");

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "Erreur : $e",
          ),
        ),
      );
    }

    setState(() {
      saving = false;
    });
  }

  /// ===================================================
  /// DASHBOARD
  /// ===================================================

  void goDashboard() {

    Navigator.pushNamedAndRemoveUntil(
      context,
      "/dashboard",
      (route) => false,
    );
  }

  /// ===================================================
  /// VALIDATOR
  /// ===================================================

  String? requiredField(String? value) {

    if (value == null ||
        value.trim().isEmpty) {

      return "Champ obligatoire";
    }

    return null;
  }

  /// ===================================================
  /// FIELD
  /// ===================================================

  Widget champ({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {

    return TextFormField(

      controller: controller,

      validator: requiredField,

      decoration: InputDecoration(

        labelText: label,

        prefixIcon: Icon(icon),

        filled: true,

        fillColor:
            const Color(0xffF8FAFC),

        border: OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(14),

          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// ===================================================
  /// DISPOSE
  /// ===================================================

  @override
  void dispose() {

    nom.dispose();
    adresse.dispose();
    ville.dispose();
    telephone.dispose();
    email.dispose();
    latitude.dispose();
    longitude.dispose();

    super.dispose();
  }

  /// ===================================================
  /// UI
  /// ===================================================

  @override
  Widget build(BuildContext context) {

    if (loading) {

      return const Scaffold(

        body: Center(

          child:
              CircularProgressIndicator(
            color:
                Color(0xff16A34A),
          ),
        ),
      );
    }

    return Scaffold(

      backgroundColor:
          const Color(0xffF5F8F7),

      body: Center(

        child: Container(

          width: 1200,
          height: 760,

          margin:
              const EdgeInsets.all(20),

          decoration: BoxDecoration(

            color: Colors.white,

            borderRadius:
                BorderRadius.circular(28),

            boxShadow: [

              BoxShadow(

                color:
                    Colors.black.withOpacity(
                  0.07,
                ),

                blurRadius: 25,

                offset:
                    const Offset(0, 8),
              ),
            ],
          ),

          child: Row(

            children: [

              /// =====================================
              /// LEFT
              /// =====================================

              Expanded(

                flex: 4,

                child: Container(

                  padding:
                      const EdgeInsets.all(
                    40,
                  ),

                  decoration:
                      const BoxDecoration(

                    gradient:
                        LinearGradient(

                      colors: [

                        Color(0xff16A34A),

                        Color(0xff22C55E),
                      ],
                    ),

                    borderRadius:
                        BorderRadius.only(

                      topLeft:
                          Radius.circular(
                        28,
                      ),

                      bottomLeft:
                          Radius.circular(
                        28,
                      ),
                    ),
                  ),

                  child: Center(

                    child: Column(

                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        const Icon(

                          Icons.local_pharmacy,

                          color: Colors.white,

                          size: 80,
                        ),

                        const SizedBox(
                          height: 25,
                        ),

                        const Text(

                          "Ma Pharmacie",

                          style: TextStyle(

                            color:
                                Colors.white,

                            fontSize: 34,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        Text(

                          pharmacieCreee

                              ? "Votre pharmacie est déjà enregistrée."

                              : "Créez votre pharmacie pour accéder au dashboard.",

                          textAlign:
                              TextAlign.center,

                          style:
                              const TextStyle(

                            color:
                                Colors.white70,

                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              /// =====================================
              /// RIGHT
              /// =====================================

              Expanded(

                flex: 6,

                child: Padding(

                  padding:
                      const EdgeInsets.all(
                    35,
                  ),

                  child: Form(

                    key: _formKey,

                    child:
                        SingleChildScrollView(

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          const Text(

                            "Informations pharmacie",

                            style: TextStyle(

                              fontSize: 28,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 25,
                          ),

                          GridView.count(

                            shrinkWrap: true,

                            crossAxisCount: 2,

                            crossAxisSpacing: 18,

                            mainAxisSpacing: 18,

                            childAspectRatio: 4.5,

                            physics:
                                const NeverScrollableScrollPhysics(),

                            children: [

                              champ(
                                label:
                                    "Nom pharmacie",
                                controller:
                                    nom,
                                icon:
                                    Icons.store,
                              ),

                              champ(
                                label:
                                    "Ville",
                                controller:
                                    ville,
                                icon:
                                    Icons.location_city,
                              ),

                              champ(
                                label:
                                    "Adresse",
                                controller:
                                    adresse,
                                icon:
                                    Icons.place,
                              ),

                              champ(
                                label:
                                    "Téléphone",
                                controller:
                                    telephone,
                                icon:
                                    Icons.phone,
                              ),

                              champ(
                                label:
                                    "Email",
                                controller:
                                    email,
                                icon:
                                    Icons.email,
                              ),

                              champ(
                                label:
                                    "Latitude",
                                controller:
                                    latitude,
                                icon:
                                    Icons.gps_fixed,
                              ),

                              champ(
                                label:
                                    "Longitude",
                                controller:
                                    longitude,
                                icon:
                                    Icons.gps_not_fixed,
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          /// GARDE

                          Container(

                            padding:
                                const EdgeInsets.all(
                              14,
                            ),

                            decoration:
                                BoxDecoration(

                              color:
                                  Colors.green.withOpacity(
                                0.07,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                16,
                              ),
                            ),

                            child:
                                SwitchListTile(

                              value: garde,

                              onChanged: (v) {

                                setState(() {

                                  garde = v;
                                });
                              },

                              activeColor:
                                  Colors.green,

                              title: const Text(
                                "Pharmacie de garde",
                              ),

                              secondary:
                                  const Icon(
                                Icons.nightlight,
                                color:
                                    Colors.orange,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 30,
                          ),

                          /// =================================
                          /// ENREGISTRER
                          /// =================================

                          SizedBox(

                            width:
                                double.infinity,

                            height: 56,

                            child:
                                ElevatedButton(

                              onPressed:

                                  (saving ||
                                          pharmacieCreee)

                                      ? null

                                      : enregistrer,

                              style:
                                  ElevatedButton.styleFrom(

                                backgroundColor:

                                    pharmacieCreee

                                        ? Colors.grey

                                        : const Color(
                                            0xff16A34A,
                                          ),

                                disabledBackgroundColor:
                                    Colors.grey,

                                shape:
                                    RoundedRectangleBorder(

                                  borderRadius:
                                      BorderRadius.circular(
                                    16,
                                  ),
                                ),
                              ),

                              child:

                                  saving

                                      ? const CircularProgressIndicator(
                                          color:
                                              Colors.white,
                                        )

                                      : Text(

                                          pharmacieCreee

                                              ? "PHARMACIE DÉJÀ CRÉÉE"

                                              : "ENREGISTRER LA PHARMACIE",

                                          style:
                                              const TextStyle(

                                            color:
                                                Colors.white,

                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                            ),
                          ),

                          const SizedBox(
                            height: 16,
                          ),

                          /// =================================
                          /// DASHBOARD
                          /// =================================

                          SizedBox(

                            width:
                                double.infinity,

                            height: 56,

                            child:
                                ElevatedButton(

                              onPressed:

                                  pharmacieCreee

                                      ? goDashboard

                                      : null,

                              style:
                                  ElevatedButton.styleFrom(

                                backgroundColor:

                                    pharmacieCreee

                                        ? const Color(
                                            0xff16A34A,
                                          )

                                        : Colors.grey,

                                disabledBackgroundColor:
                                    Colors.grey,

                                shape:
                                    RoundedRectangleBorder(

                                  borderRadius:
                                      BorderRadius.circular(
                                    16,
                                  ),
                                ),
                              ),

                              child:
                                  const Text(

                                "ACCÉDER À MON ESPACE",

                                style: TextStyle(

                                  color:
                                      Colors.white,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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