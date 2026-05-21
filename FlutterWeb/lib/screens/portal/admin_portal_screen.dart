import 'package:flutter/material.dart';

import '../../services/portal_service.dart';
import '../../services/session_service.dart';

import '../pharmacie/admin_pharma_screen.dart';

class AdminPortalScreen extends StatefulWidget {
  const AdminPortalScreen({super.key});

  @override
  State<AdminPortalScreen> createState() =>
      _AdminPortalScreenState();
}

class _AdminPortalScreenState
    extends State<AdminPortalScreen> {

  bool loading = true;

  /// 🔥 pharmacie existe ?
  bool hasPharma = false;

  /// 🔥 data pharmacie
  Map<String, dynamic>? pharma;

  /// 🔥 admin connecté
  int? adminId;

  @override
  void initState() {
    super.initState();

    initPortal();
  }

  /// =====================================================
  /// INIT PORTAL
  /// =====================================================

  Future<void> initPortal() async {

    try {

      /// 🔥 récupérer admin connecté
      adminId =
          await SessionService.getAdminId();

      print(
        "ADMIN CONNECTÉ => $adminId",
      );

      /// 🔥 sécurité
      if (adminId == null) {

        setState(() {
          loading = false;
        });

        return;
      }

      /// 🔥 vérifier pharmacie
      final res =
          await PortalService.checkPharmacy(
        adminId!,
      );

      print(
        "CHECK PHARMACY => $res",
      );

      print("HAS PHARMA => $hasPharma");

      if (res["success"] == true) {

  setState(() {

    hasPharma =

        res["has_pharmacy"] == true ||

        res["has_pharmacy"] == 1 ||

        res["has_pharmacy"] == "1";

    pharma =
        res["pharmacy"];
  });
}

    } catch (e) {

      print(
        "PORTAL ERROR => $e",
      );
    }

    setState(() {
      loading = false;
    });
  }

  /// =====================================================
  /// NAVIGATION DASHBOARD
  /// =====================================================

  void goDashboard() {

    Navigator.pushReplacementNamed(
      context,
      "/dashboard",
    );
  }

  /// =====================================================
  /// NAVIGATION CREATE PHARMACY
  /// =====================================================

  void goCreatePharmacy() {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                const AdminPharmaScreen(),
      ),
    ).then((_) {

      /// 🔥 re-check après création
      initPortal();
    });
  }

  /// =====================================================
  /// UI
  /// =====================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(
        0xffF5F8F7,
      ),

      body:
          loading

              ? const Center(
                  child:
                      CircularProgressIndicator(
                    color:
                        Color(
                      0xff16A34A,
                    ),
                  ),
                )

              : Center(

                  child: Container(

                    width: 1050,
                    height: 560,

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        30,
                      ),

                      boxShadow: [

                        BoxShadow(

                          color:
                              Colors.black.withOpacity(
                            0.08,
                          ),

                          blurRadius:
                              30,

                          offset:
                              const Offset(
                            0,
                            10,
                          ),
                        ),
                      ],
                    ),

                    child: Row(

                      children: [

                        /// ====================================
                        /// LEFT SIDE
                        /// ====================================

                        Expanded(

                          flex: 5,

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

                                  Color(
                                    0xff0F9D58,
                                  ),

                                  Color(
                                    0xff16A34A,
                                  ),
                                ],
                              ),

                              borderRadius:
                                  BorderRadius.only(

                                topLeft:
                                    Radius.circular(
                                  30,
                                ),

                                bottomLeft:
                                    Radius.circular(
                                  30,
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

                                    color:
                                        Colors.white,

                                    size: 85,
                                  ),

                                  const SizedBox(
                                    height: 25,
                                  ),

                                  const Text(

                                    "Admin PharmaMax",

                                    style:
                                        TextStyle(

                                      color:
                                          Colors.white,

                                      fontSize:
                                          36,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 15,
                                  ),

                                  Text(

                                    hasPharma

                                        ? "Votre pharmacie est prête à être gérée."

                                        : "Créez votre pharmacie pour commencer.",

                                    textAlign:
                                        TextAlign.center,

                                    style:
                                        const TextStyle(

                                      color:
                                          Colors.white70,

                                      fontSize:
                                          16,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 35,
                                  ),

                                  if (hasPharma)

                                    Container(

                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),

                                      decoration:
                                          BoxDecoration(

                                        color:
                                            Colors.white.withOpacity(
                                          0.15,
                                        ),

                                        borderRadius:
                                            BorderRadius.circular(
                                          14,
                                        ),
                                      ),

                                      child: Text(

                                        pharma?["nom"] ??
                                            "Ma pharmacie",

                                        style:
                                            const TextStyle(

                                          color:
                                              Colors.white,

                                          fontWeight:
                                              FontWeight.bold,

                                          fontSize:
                                              16,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        /// ====================================
                        /// RIGHT SIDE
                        /// ====================================

                        Expanded(

                          flex: 5,

                          child: Padding(

                            padding:
                                const EdgeInsets.all(
                              45,
                            ),

                            child: Column(

                              mainAxisAlignment:
                                  MainAxisAlignment.center,

                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                const Text(

                                  "Bienvenue 👋",

                                  style:
                                      TextStyle(

                                    fontSize:
                                        32,

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(
                                  height: 10,
                                ),

                                Text(

                                  hasPharma

                                      ? "Votre pharmacie existe déjà. Vous pouvez accéder au dashboard."

                                      : "Vous devez d'abord créer votre pharmacie.",

                                  style:
                                      const TextStyle(

                                    color:
                                        Colors.grey,

                                    fontSize:
                                        15,
                                  ),
                                ),

                                const SizedBox(
                                  height: 45,
                                ),

                                /// ============================
                                /// DASHBOARD BUTTON
                                /// ============================

                                SizedBox(

                                  width:
                                      double.infinity,

                                  height:
                                      58,

                                  child:
                                      ElevatedButton.icon(

                                    onPressed:

                                        hasPharma
                                            ? goDashboard
                                            : null,

                                    icon:
                                        const Icon(
                                      Icons.dashboard,
                                    ),

                                    label:
                                        const Text(

                                      "Accéder à mon espace Admin",

                                      style:
                                          TextStyle(

                                        fontWeight:
                                            FontWeight.bold,

                                        fontSize:
                                            16,
                                      ),
                                    ),

                                    style:
                                        ElevatedButton.styleFrom(

                                      backgroundColor:

                                          hasPharma

                                              ? const Color(
                                                  0xff16A34A,
                                                )

                                              : Colors.grey.shade400,

                                      disabledBackgroundColor:
                                          Colors.grey.shade400,

                                      foregroundColor:
                                          Colors.white,

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 20,
                                ),

                                /// ============================
                                /// CREATE PHARMACY BUTTON
                                /// ============================

                                SizedBox(

                                  width:
                                      double.infinity,

                                  height:
                                      58,

                                  child:
                                      ElevatedButton.icon(

                                    onPressed:

                                        hasPharma
                                            ? null
                                            : goCreatePharmacy,

                                    icon:
                                        const Icon(
                                      Icons.add_business,
                                    ),

                                    label:
                                        Text(

                                      hasPharma

                                          ? "Pharmacie déjà créée"

                                          : "Créer ma pharmacie",

                                      style:
                                          const TextStyle(

                                        fontWeight:
                                            FontWeight.bold,

                                        fontSize:
                                            16,
                                      ),
                                    ),

                                    style:
                                        ElevatedButton.styleFrom(

                                      backgroundColor:

                                          hasPharma

                                              ? Colors.grey.shade400

                                              : const Color(
                                                  0xff16A34A,
                                                ),

                                      disabledBackgroundColor:
                                          Colors.grey.shade400,

                                      foregroundColor:
                                          Colors.white,

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 35,
                                ),

                                /// ============================
                                /// STATUS CARD
                                /// ============================

                                Container(

                                  width:
                                      double.infinity,

                                  padding:
                                      const EdgeInsets.all(
                                    20,
                                  ),

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        const Color(
                                      0xffF8FAFC,
                                    ),

                                    borderRadius:
                                        BorderRadius.circular(
                                      18,
                                    ),
                                  ),

                                  child: Row(

                                    children: [

                                      Container(

                                        width: 55,
                                        height: 55,

                                        decoration:
                                            BoxDecoration(

                                          color:

                                              hasPharma

                                                  ? Colors.green.withOpacity(
                                                      0.15,
                                                    )

                                                  : Colors.orange.withOpacity(
                                                      0.15,
                                                    ),

                                          borderRadius:
                                              BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: Icon(

                                          hasPharma

                                              ? Icons.check_circle

                                              : Icons.warning_amber_rounded,

                                          color:

                                              hasPharma

                                                  ? Colors.green

                                                  : Colors.orange,
                                        ),
                                      ),

                                      const SizedBox(
                                        width: 16,
                                      ),

                                      Expanded(

                                        child: Column(

                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [

                                            Text(

                                              hasPharma

                                                  ? "Pharmacie configurée"

                                                  : "Configuration requise",

                                              style:
                                                  const TextStyle(

                                                fontWeight:
                                                    FontWeight.bold,

                                                fontSize:
                                                    16,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: 5,
                                            ),

                                            Text(

                                              hasPharma

                                                  ? "Votre espace admin est prêt."

                                                  : "Veuillez créer votre pharmacie pour continuer.",

                                              style:
                                                  const TextStyle(

                                                color:
                                                    Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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