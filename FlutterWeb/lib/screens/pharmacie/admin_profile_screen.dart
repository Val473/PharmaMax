import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_profile_service.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() =>
      _AdminProfileScreenState();
}

class _AdminProfileScreenState
    extends State<AdminProfileScreen> {

  final nom =
      TextEditingController();

  final email =
      TextEditingController();

  final telephone =
      TextEditingController();

  final adresse =
      TextEditingController();

  bool loading = false;

  bool loadingProfile = true;

  String? photo;

  /// ADMIN ID
  final int adminId = 1;

  @override
  void initState() {
    super.initState();

    loadProfile();
  }

  Future<void> loadProfile() async {

    final data =
        await DashboardProfileService
            .getProfile(adminId);

    if (data["success"] == true) {

      final p = data["profile"];

      nom.text =
          p["nom"] ?? "";

      email.text =
          p["email"] ?? "";

      telephone.text =
          p["telephone"] ?? "";

      adresse.text =
          p["adresse"] ?? "";

      photo =
          p["photo"];
    }

    setState(() {
      loadingProfile = false;
    });
  }

  @override
  void dispose() {

    nom.dispose();

    email.dispose();

    telephone.dispose();

    adresse.dispose();

    super.dispose();
  }

  Future<void> saveProfile() async {

    setState(() {
      loading = true;
    });

    final res =
        await DashboardProfileService
            .updateProfile(

      adminId: adminId,

      nom: nom.text,

      email: email.text,

      telephone: telephone.text,

      adresse: adresse.text,
    );

    setState(() {
      loading = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(
        backgroundColor:
            res["success"] == true
            ? Colors.green
            : Colors.red,

        content: Text(
          res["message"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (loadingProfile) {
      return const Center(
        child:
            CircularProgressIndicator(
          color: Color(0xff16A34A),
        ),
      );
    }

    return SingleChildScrollView(

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          /// HEADER
          const Text(

            "👤 Mon Profil",

            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          /// TOP CARD
          Container(

            width: double.infinity,

            padding:
                const EdgeInsets.all(
              25,
            ),

            decoration: BoxDecoration(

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

                CircleAvatar(

                  radius: 42,

                  backgroundColor:
                      Colors.white,

                  backgroundImage:
                      photo != null &&
                              photo!
                                  .isNotEmpty
                          ? NetworkImage(
                              "http://localhost/PharmaMax/$photo",
                            )
                          : null,

                  child:
                      photo == null ||
                              photo!.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 45,
                              color: Color(
                                0xff16A34A,
                              ),
                            )
                          : null,
                ),

                const SizedBox(width: 18),

                Expanded(
                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      Text(

                        nom.text.isEmpty
                            ? "Administrateur"
                            : nom.text,

                        style:
                            const TextStyle(

                          color:
                              Colors.white,

                          fontSize: 24,

                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                          height: 6),

                      const Text(

                        "Gestionnaire de pharmacie",

                        style: TextStyle(
                          color:
                              Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                OutlinedButton.icon(

                  onPressed: () {},

                  icon: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                  ),

                  label: const Text(

                    "Photo",

                    style: TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),

                  style:
                      OutlinedButton
                          .styleFrom(

                    side:
                        const BorderSide(
                      color:
                          Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          /// FORM CARD
          Container(

            width: double.infinity,

            padding:
                const EdgeInsets.all(
              24,
            ),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(
                20,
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
              children: [

                rowFields(

                  field(
                    "Nom complet",
                    nom,
                    Icons.person,
                  ),

                  field(
                    "Email",
                    email,
                    Icons.email,
                  ),
                ),

                const SizedBox(
                    height: 18),

                rowFields(

                  field(
                    "Téléphone",
                    telephone,
                    Icons.phone,
                  ),

                  field(
                    "Adresse",
                    adresse,
                    Icons.location_on,
                  ),
                ),

                const SizedBox(
                    height: 25),

                SizedBox(

                  width:
                      double.infinity,

                  height: 55,

                  child:
                      ElevatedButton.icon(

                    onPressed:
                        loading
                            ? null
                            : saveProfile,

                    icon:
                        loading
                            ? const SizedBox(

                                height: 18,

                                width: 18,

                                child:
                                    CircularProgressIndicator(

                                  strokeWidth:
                                      2,

                                  color: Colors
                                      .white,
                                ),
                              )
                            : const Icon(
                                Icons.save,
                              ),

                    label: Text(

                      loading
                          ? "Enregistrement..."
                          : "Mettre à jour le profil",
                    ),

                    style:
                        ElevatedButton
                            .styleFrom(

                      backgroundColor:
                          const Color(
                        0xff16A34A,
                      ),

                      foregroundColor:
                          Colors.white,

                      shape:
                          RoundedRectangleBorder(

                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// FIELD
  Widget field(

    String label,

    TextEditingController controller,

    IconData icon,
  ) {

    return TextFormField(

      controller: controller,

      decoration: InputDecoration(

        labelText: label,

        prefixIcon: Icon(icon),

        filled: true,

        fillColor:
            const Color(0xffF8FAFC),

        border:
            OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(
            14,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    );
  }

  /// ROW 2 FIELDS
  Widget rowFields(
    Widget left,
    Widget right,
  ) {

    return Row(
      children: [

        Expanded(
          child: left,
        ),

        const SizedBox(width: 18),

        Expanded(
          child: right,
        ),
      ],
    );
  }
}