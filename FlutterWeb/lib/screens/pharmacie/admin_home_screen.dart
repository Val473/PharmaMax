import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() =>
      _AdminHomeScreenState();
}

class _AdminHomeScreenState
    extends State<AdminHomeScreen> {
  bool loading = true;

  Map<String, dynamic>? pharmacy;

  int? adminId;

  @override
  void initState() {
    super.initState();
    initData();
  }

  /// INIT
  Future<void> initData() async {
    adminId =
        await SessionService.getAdminId();

    if (adminId == null) {
      setState(() => loading = false);
      return;
    }

    fetchPharmacy();
  }

  /// GET PHARMACY
  Future<void> fetchPharmacy() async {
    try {
      final res = await ApiService.get(
        "pharmacies/my_pharmacy.php?admin_id=$adminId",
      );

      setState(() {
        pharmacy =
            res["pharmacy"] ??
            res["data"];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child:
            CircularProgressIndicator(
          color: Color(0xFF27AE60),
        ),
      );
    }

    if (pharmacy == null) {
      return const Center(
        child: Text(
          "Aucune pharmacie trouvée",
          style: TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.w600,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(20),
      child: Column(
        children: [

          /// TOP CARD
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(
              25,
            ),
            decoration:
                BoxDecoration(
              gradient:
                  const LinearGradient(
                colors: [
                  Color(0xff16A34A),
                  Color(0xff22C55E),
                ],
              ),
              borderRadius:
                  BorderRadius.circular(
                22,
              ),
            ),

            child: Row(
              children: [

                Container(
                  width: 80,
                  height: 80,
                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),
                  child: const Icon(
                    Icons
                        .local_pharmacy,
                    size: 45,
                    color: Color(
                      0xff16A34A,
                    ),
                  ),
                ),

                const SizedBox(
                    width: 18),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        pharmacy!["nom"] ??
                            "",
                        style:
                            const TextStyle(
                          color: Colors
                              .white,
                          fontSize: 28,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                          height: 8),

                      const Text(
                        "Bienvenue dans votre espace administrateur",
                        style:
                            TextStyle(
                          color: Colors
                              .white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          /// STATS
          Row(
            children: [

              Expanded(
                child: statCard(
                  "Produits",
                  "0",
                  Icons.medication,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: statCard(
                  "Stock",
                  "0",
                  Icons.inventory,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: statCard(
                  "Commandes",
                  "0",
                  Icons.shopping_cart,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: statCard(
                  "Clients",
                  "0",
                  Icons.people,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          /// DETAILS
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(
              25,
            ),
            decoration:
                BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(
                22,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(
                    0.04,
                  ),
                  blurRadius: 12,
                  offset:
                      const Offset(
                    0,
                    5,
                  ),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [

                const Text(
                  "🏥 Informations pharmacie",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                    height: 20),

                info(
                  "Adresse",
                  pharmacy!["adresse"] ??
                      "",
                ),

                info(
                  "Ville",
                  pharmacy!["ville"] ??
                      "",
                ),

                info(
                  "Téléphone",
                  pharmacy!["telephone"] ??
                      "",
                ),

                info(
                  "Email",
                  pharmacy!["email"] ??
                      "",
                ),

                info(
                  "Propriétaire",
                  pharmacy![
                          "proprietaire"] ??
                      "",
                ),

                const SizedBox(
                    height: 18),

                Container(
                  padding:
                      const EdgeInsets
                          .all(12),
                  decoration:
                      BoxDecoration(
                    color: pharmacy![
                                "is_garde"] ==
                            1
                        ? Colors.green
                            .withOpacity(
                            0.10)
                        : Colors.red
                            .withOpacity(
                            0.10),
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Text(
                    pharmacy![
                                "is_garde"] ==
                            1
                        ? "Pharmacie de garde active"
                        : "Pharmacie non de garde",
                    style:
                        TextStyle(
                      color: pharmacy![
                                  "is_garde"] ==
                              1
                          ? Colors.green
                          : Colors.red,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// INFO ROW
  Widget info(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(
            title,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
          Text(value),
        ],
      ),
    );
  }

  /// CARD STAT
  Widget statCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(18),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(
              0.04,
            ),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color:
                const Color(
              0xff16A34A,
            ),
            size: 32,
          ),
          const SizedBox(
              height: 10),
          Text(
            value,
            style:
                const TextStyle(
              fontSize: 24,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          const SizedBox(
              height: 5),
          Text(
            title,
            style:
                const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}