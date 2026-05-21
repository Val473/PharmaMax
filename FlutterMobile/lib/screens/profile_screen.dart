import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool loading = true;

  int userId = 1; // 🔥 à remplacer

  final nom = TextEditingController();
  final email = TextEditingController();
  final telephone = TextEditingController();

  File? imageFile;

  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // 📥 Charger profil
  Future<void> loadProfile() async {
    final res = await ApiService.get('users/profile.php?user_id=$userId');

    if (res['status'] == 'success') {
      final user = res['data'];

      setState(() {
        nom.text = user['nom'] ?? "";
        email.text = user['email'] ?? "";
        telephone.text = user['telephone'] ?? "";
        loading = false;
      });
    }
  }

  // 📷 Choisir image
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  // 💾 Sauvegarder
  Future<void> saveProfile() async {

    final data = {
      "user_id": userId.toString(),
      "nom": nom.text,
      "email": email.text,
      "telephone": telephone.text,
    };

    if (imageFile != null) {
      data["image"] = imageFile!.path;
    }

    final res = await ApiService.post('users/update_profile.php', data);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? "Profil mis à jour")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Profil"),
        backgroundColor: const Color(0xFF27AE60),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [

                  // 👤 PHOTO
                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      backgroundImage:
                          imageFile != null ? FileImage(imageFile!) : null,
                      child: imageFile == null
                          ? const Icon(Icons.camera_alt, size: 30)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🧑 NOM
                  TextField(
                    controller: nom,
                    decoration: const InputDecoration(
                      labelText: "Nom",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 📧 EMAIL
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 📞 TEL
                  TextField(
                    controller: telephone,
                    decoration: const InputDecoration(
                      labelText: "Téléphone",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 💾 SAVE
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      child: const Text("Enregistrer"),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ⚙️ PARAMETRES
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text("Paramètres"),
                    onTap: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),

                  // 🔔 NOTIFICATIONS
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text("Notifications"),
                    onTap: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                  ),

                  // 🚪 LOGOUT
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text("Déconnexion"),
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),
            ),
    );
  }
}