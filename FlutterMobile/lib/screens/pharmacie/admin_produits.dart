import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';

class AdminProduits extends StatefulWidget {
  final int adminId;

  const AdminProduits({
    super.key,
    required this.adminId,
  });

  @override
  State<AdminProduits> createState() =>
      _AdminProduitsState();
}

class _AdminProduitsState
    extends State<AdminProduits> {
  final _formKey =
      GlobalKey<FormState>();

  final nom =
      TextEditingController();

  final description =
      TextEditingController();

  final prix =
      TextEditingController();

  final stock =
      TextEditingController();

  File? imageFile;

  bool loading = false;

  final picker = ImagePicker();

  Future<void> pickImage() async {
    final picked =
        await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (picked != null) {
      setState(() {
        imageFile = File(
          picked.path,
        );
      });
    }
  }

  String? validate(
      String? value) {
    if (value == null ||
        value.trim().isEmpty) {
      return "Champ obligatoire";
    }
    return null;
  }

  Future<void>
      ajouterProduit() async {
    if (!_formKey.currentState!
        .validate()) return;

    FocusScope.of(context)
        .unfocus();

    setState(() =>
        loading = true);

    try {
      Map<String, dynamic>
          data = {
        "nom":
            nom.text.trim(),
        "description":
            description.text
                .trim(),
        "price":
            prix.text.trim(),
        "stock":
            stock.text.trim(),

        // 🔥 lié à pharmacie
        "pharmacie_id":
            widget.adminId,
      };

      if (imageFile != null) {
        data["image"] =
            imageFile!.path;
      }

      final res =
          await ApiService.post(
        'produits/produits.php',
        data,
      );

      setState(() =>
          loading = false);

      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ??
                "Produit ajouté",
          ),
        ),
      );

      nom.clear();
      description.clear();
      prix.clear();
      stock.clear();

      setState(() {
        imageFile = null;
      });

      Navigator.pop(
          context, true);
    } catch (e) {
      setState(() =>
          loading = false);

      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
              "Erreur serveur"),
        ),
      );
    }
  }

  Widget champ({
    required TextEditingController
        controller,
    required String label,
    IconData? icon,
    TextInputType? type,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
              bottom: 14),
      child: TextFormField(
        controller:
            controller,
        validator: validate,
        keyboardType:
            type,
        maxLines:
            maxLines,
        decoration:
            InputDecoration(
          prefixIcon: icon !=
                  null
              ? Icon(icon)
              : null,
          labelText:
              label,
          filled: true,
          fillColor:
              Colors.white,
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
                    14),
            borderSide:
                BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nom.dispose();
    description.dispose();
    prix.dispose();
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(
              0xFFF4F7FA),

      body: SafeArea(
        child:
            SingleChildScrollView(
          padding:
              const EdgeInsets.all(
                  18),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets
                          .all(
                          18),

                  decoration:
                      BoxDecoration(
                    color: Colors
                        .white,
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
                        radius:
                            34,
                        backgroundColor:
                            const Color(
                                    0xFF27AE60)
                                .withOpacity(
                                    0.12),

                        child:
                            const Icon(
                          Icons
                              .inventory_2,
                          color: Color(
                              0xFF27AE60),
                          size:
                              36,
                        ),
                      ),

                      const SizedBox(
                          height:
                              12),

                      const Text(
                        "Ajouter un produit",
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
                          height:
                              20),

                      champ(
                        controller:
                            nom,
                        label:
                            "Nom produit",
                        icon: Icons
                            .medical_services,
                      ),

                      champ(
                        controller:
                            description,
                        label:
                            "Description",
                        icon: Icons
                            .description,
                        maxLines:
                            3,
                      ),

                      champ(
                        controller:
                            prix,
                        label:
                            "Prix",
                        icon: Icons
                            .payments,
                        type:
                            TextInputType.number,
                      ),

                      champ(
                        controller:
                            stock,
                        label:
                            "Stock",
                        icon: Icons
                            .warehouse,
                        type:
                            TextInputType.number,
                      ),

                      const SizedBox(
                          height:
                              8),

                      Container(
                        padding:
                            const EdgeInsets.all(
                                14),
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .white,
                          borderRadius:
                              BorderRadius.circular(
                                  14),
                        ),

                        child:
                            Row(
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton
                                  .styleFrom(
                                backgroundColor:
                                    const Color(
                                        0xFF27AE60),
                              ),
                              onPressed:
                                  pickImage,
                              icon:
                                  const Icon(
                                      Icons
                                          .image),
                              label:
                                  const Text(
                                      "Image"),
                            ),

                            const SizedBox(
                                width:
                                    12),

                            Expanded(
                              child: Text(
                                imageFile !=
                                        null
                                    ? "Image sélectionnée ✅"
                                    : "Aucune image",
                                overflow:
                                    TextOverflow
                                        .ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                          height:
                              20),

                      SizedBox(
                        width: double
                            .infinity,
                        height:
                            52,

                        child:
                            ElevatedButton(
                          style:
                              ElevatedButton
                                  .styleFrom(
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
                                  : ajouterProduit,

                          child:
                              loading
                                  ? const CircularProgressIndicator(
                                      color:
                                          Colors.white,
                                    )
                                  : const Text(
                                      "AJOUTER PRODUIT",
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