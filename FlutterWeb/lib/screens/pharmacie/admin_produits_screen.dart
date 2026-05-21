import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_produit_service.dart';


class AdminProduitsScreen extends StatefulWidget {
  final int adminId;

  const AdminProduitsScreen({
    super.key,
    required this.adminId,
  });

  @override
  State<AdminProduitsScreen> createState() =>
      _AdminProduitsScreenState();
}

class _AdminProduitsScreenState
    extends State<AdminProduitsScreen> {
  final _formKey =
      GlobalKey<FormState>();

  final nom =
      TextEditingController();

  final categorie =
      TextEditingController();

  final prix =
      TextEditingController();

  final stock =
      TextEditingController();

  final description =
      TextEditingController();

  bool loading = false;

  final List<String> categories = [
    "Antalgique",
    "Antibiotique",
    "Vitamine",
    "Sirop",
    "Injection",
    "Autre",
  ];

  String selectedCategorie =
      "Antalgique";

  @override
  void dispose() {
    nom.dispose();
    categorie.dispose();
    prix.dispose();
    stock.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> enregistrerProduit() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => loading = true);

  final response =
      await DashboardProduitService.ajouterProduit(
    adminId: widget.adminId,
    nom: nom.text.trim(),
    categorie: selectedCategorie,
    prix: prix.text.trim(),
    stock: stock.text.trim(),
    description: description.text.trim(),
  );

  setState(() => loading = false);

  if (response["success"] == true) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response["message"]),
        backgroundColor: Colors.green,
      ),
    );

    nom.clear();
    prix.clear();
    stock.clear();
    description.clear();

  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response["message"] ?? "Erreur"),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            /// HEADER
            const Text(
              "💊 Ajouter un produit",
              style: TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            /// MAIN CARD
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
                    BorderRadius
                        .circular(22),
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
                      "Nom produit",
                      nom,
                      Icons.medication,
                    ),
                    dropdownField(),
                  ),

                  const SizedBox(
                      height: 18),

                  rowFields(
                    field(
                      "Prix (FCFA)",
                      prix,
                      Icons.money,
                      TextInputType
                          .number,
                    ),
                    field(
                      "Stock initial",
                      stock,
                      Icons.inventory,
                      TextInputType
                          .number,
                    ),
                  ),

                  const SizedBox(
                      height: 18),

                  TextFormField(
                    controller:
                        description,
                    maxLines: 4,
                    decoration:
                        InputDecoration(
                      labelText:
                          "Description",
                      alignLabelWithHint:
                          true,
                      prefixIcon:
                          const Padding(
                        padding:
                            EdgeInsets.only(
                          bottom:
                              70,
                        ),
                        child: Icon(
                          Icons
                              .description,
                        ),
                      ),
                      filled: true,
                      fillColor:
                          const Color(
                        0xffF8FAFC,
                      ),
                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                        borderSide:
                            BorderSide
                                .none,
                      ),
                    ),
                  ),

                  const SizedBox(
                      height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 56,

                    child:
                        ElevatedButton.icon(
                      onPressed:
                          loading
                              ? null
                              : enregistrerProduit,

                      icon: loading
                          ? const SizedBox(
                              height:
                                  18,
                              width:
                                  18,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2,
                                color: Colors
                                    .white,
                              ),
                            )
                          : const Icon(
                              Icons
                                  .save,
                            ),

                      label: Text(
                        loading
                            ? "Enregistrement..."
                            : "Ajouter le produit",
                      ),

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(
                          0xff16A34A,
                        ),
                        foregroundColor:
                            Colors
                                .white,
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
      ),
    );
  }

  /// FIELD
  Widget field(
    String label,
    TextEditingController controller,
    IconData icon, [
    TextInputType? type,
  ]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      validator: (value) {
        if (value == null ||
            value.trim().isEmpty) {
          return "Champ obligatoire";
        }
        return null;
      },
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

  /// DROPDOWN
  Widget dropdownField() {
    return DropdownButtonFormField<
        String>(
      value: selectedCategorie,
      items: categories
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e),
            ),
          )
          .toList(),
      onChanged: (v) {
        setState(() {
          selectedCategorie =
              v!;
        });
      },
      decoration: InputDecoration(
        labelText: "Catégorie",
        prefixIcon: const Icon(
          Icons.category,
        ),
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

  /// ROW
  Widget rowFields(
    Widget left,
    Widget right,
  ) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 18),
        Expanded(child: right),
      ],
    );
  }
}