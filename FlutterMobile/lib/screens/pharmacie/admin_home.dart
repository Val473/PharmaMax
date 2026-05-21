import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminHome extends StatefulWidget {
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final _formKey = GlobalKey<FormState>();

  final nom = TextEditingController();
  final adresse = TextEditingController();
  final ville = TextEditingController();
  final telephone = TextEditingController();
  final email = TextEditingController();
  final latitude = TextEditingController();
  final longitude = TextEditingController();
  final proprietaire = TextEditingController();

  bool loading = false;
  bool garde = false;

  Future<void> enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => loading = true);

    try {
      final res = await ApiService.post(
        'pharmacies/pharmacies.php',
        {
          "nom": nom.text.trim(),
          "adresse": adresse.text.trim(),
          "ville": ville.text.trim(),
          "telephone": telephone.text.trim(),
          "email": email.text.trim(),
          "latitude": latitude.text.trim(),
          "longitude": longitude.text.trim(),

          // ✅ VARCHAR maintenant
          "proprietaire": proprietaire.text.trim(),

          "is_garde": garde ? 1 : 0,
        },
      );

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ?? "Enregistré avec succès",
          ),
        ),
      );

      nom.clear();
      adresse.clear();
      ville.clear();
      telephone.clear();
      email.clear();
      latitude.clear();
      longitude.clear();
      proprietaire.clear();

      setState(() {
        garde = false;
      });
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur serveur"),
        ),
      );
    }
  }

  String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Champ obligatoire";
    }
    return null;
  }

  Widget champ({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: requiredField,
        keyboardType: type,
        decoration: InputDecoration(
          prefixIcon:
              icon != null ? Icon(icon) : null,
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nom.dispose();
    adresse.dispose();
    ville.dispose();
    telephone.dispose();
    email.dispose();
    latitude.dispose();
    longitude.dispose();
    proprietaire.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F7FA),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(18),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(
                          18),

                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius
                            .circular(
                                20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors
                            .black12,
                        blurRadius:
                            10,
                        offset:
                            Offset(
                                0,
                                4),
                      )
                    ],
                  ),

                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor:
                            const Color(
                                    0xFF27AE60)
                                .withOpacity(
                                    0.12),

                        child: const Icon(
                          Icons
                              .local_pharmacy,
                          color: Color(
                              0xFF27AE60),
                          size: 36,
                        ),
                      ),

                      const SizedBox(
                          height: 12),

                      const Text(
                        "Créer une pharmacie",
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight
                                  .bold,
                          fontSize:
                              18,
                        ),
                      ),

                      const SizedBox(
                          height: 20),

                      champ(
                        controller:
                            nom,
                        label:
                            "Nom pharmacie",
                        icon: Icons
                            .local_pharmacy,
                      ),

                      champ(
                        controller:
                            ville,
                        label:
                            "Ville",
                        icon: Icons
                            .location_city,
                      ),

                      champ(
                        controller:
                            adresse,
                        label:
                            "Adresse",
                        icon:
                            Icons.place,
                      ),

                      champ(
                        controller:
                            telephone,
                        label:
                            "Téléphone",
                        icon:
                            Icons.phone,
                        type:
                            TextInputType.phone,
                      ),

                      champ(
                        controller:
                            email,
                        label:
                            "Email",
                        icon:
                            Icons.email,
                        type:
                            TextInputType.emailAddress,
                      ),

                      champ(
                        controller:
                            proprietaire,
                        label:
                            "Propriétaire",
                        icon:
                            Icons.person,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child:
                                champ(
                              controller:
                                  latitude,
                              label:
                                  "Latitude",
                              icon: Icons
                                  .gps_fixed,
                              type:
                                  TextInputType.number,
                            ),
                          ),

                          const SizedBox(
                              width:
                                  10),

                          Expanded(
                            child:
                                champ(
                              controller:
                                  longitude,
                              label:
                                  "Longitude",
                              icon: Icons
                                  .gps_not_fixed,
                              type:
                                  TextInputType.number,
                            ),
                          ),
                        ],
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              14,
                          vertical:
                              5,
                        ),

                        decoration:
                            BoxDecoration(
                          color: Colors
                              .green
                              .withOpacity(
                                  0.08),
                          borderRadius:
                              BorderRadius.circular(
                                  14),
                        ),

                        child:
                            SwitchListTile(
                          contentPadding:
                              EdgeInsets.zero,
                          value:
                              garde,
                          activeColor:
                              Colors.green,
                          onChanged:
                              (v) {
                            setState(
                                () {
                              garde =
                                  v;
                            });
                          },
                          title:
                              const Text(
                            "Activer garde",
                          ),
                          secondary:
                              const Icon(
                            Icons
                                .nightlight,
                            color: Colors
                                .orange,
                          ),
                        ),
                      ),

                      const SizedBox(
                          height: 20),

                      SizedBox(
                        width: double
                            .infinity,
                        height: 52,

                        child:
                            ElevatedButton(
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(
                                    0xFF27AE60),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                      14),
                            ),
                          ),

                          onPressed:
                              loading
                                  ? null
                                  : enregistrer,

                          child:
                              loading
                                  ? const CircularProgressIndicator(
                                      color:
                                          Colors.white,
                                    )
                                  : const Text(
                                      "ENREGISTRER",
                                      style:
                                          TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                        fontSize:
                                            16,
                                      ),
                                    ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}