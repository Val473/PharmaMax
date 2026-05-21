import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  bool loading = true;

  bool modeNuit = false;
  bool modeDemo = false;

  TextEditingController ville = TextEditingController();
  TextEditingController assurance = TextEditingController();
  TextEditingController nombreResultat = TextEditingController();

  int userId = 1; // 🔥 remplacer par login réel

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // 📥 Charger paramètres
  Future<void> loadSettings() async {
    final res = await ApiService.get(
      'parametres_users.php?user_id=$userId',
    );

    if (res['status'] == 'success') {
      final data = res['parametres'];

      setState(() {
        modeNuit = data['mode_nuit'] == 1;
        modeDemo = data['mode_demo'] == 1;

        ville.text = data['ville_preferee'] ?? "";
        assurance.text = data['assurance'] ?? "";
        nombreResultat.text = data['nombre_resultat'].toString();

        loading = false;
      });
    }
  }

  // 💾 Sauvegarder paramètres
  Future<void> saveSettings() async {
    final res = await ApiService.post(
      'parametres_users.php?user_id=$userId',
      {
        "mode_nuit": modeNuit ? 1 : 0,
        "mode_demo": modeDemo ? 1 : 0,
        "ville_preferee": ville.text,
        "assurance": assurance.text,
        "nombre_resultat": nombreResultat.text,
      },
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? "Sauvegardé")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres"),
        backgroundColor: const Color(0xFF27AE60),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [

                  // 🌙 Mode nuit
                  SwitchListTile(
                    title: const Text("Mode nuit"),
                    value: modeNuit,
                    onChanged: (val) {
                      setState(() => modeNuit = val);
                    },
                  ),

                  // 🧪 Mode démo
                  SwitchListTile(
                    title: const Text("Mode démo"),
                    value: modeDemo,
                    onChanged: (val) {
                      setState(() => modeDemo = val);
                    },
                  ),

                  const SizedBox(height: 10),

                  // 🏙 Ville préférée
                  TextField(
                    controller: ville,
                    decoration: const InputDecoration(
                      labelText: "Ville préférée",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 🛡 Assurance
                  TextField(
                    controller: assurance,
                    decoration: const InputDecoration(
                      labelText: "Assurance",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 🔢 Nombre de résultats
                  TextField(
                    controller: nombreResultat,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Nombre de résultats",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 💾 BUTTON SAVE
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveSettings,
                      child: const Text("Enregistrer"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}