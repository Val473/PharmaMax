import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../services/api_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {

  File? image;
  bool loading = false;
  List resultats = [];

  final picker = ImagePicker();

  // OUVRIR CAMERA
  Future<void> openCamera() async {
    final XFile? file = await picker.pickImage(
      source: ImageSource.camera,
    );

    if (file != null) {
      setState(() {
        image = File(file.path);
      });

      await analyzeImage(image!);
    }
  }

  // OCR
  Future<void> analyzeImage(File file) async {
    setState(() => loading = true);

    final inputImage = InputImage.fromFile(file);
    final textRecognizer = TextRecognizer();

    final result = await textRecognizer.processImage(inputImage);

    textRecognizer.close();

    String text = result.text;

    await searchMedicaments(text);
  }

  //  EXTRACTION + API
  Future<void> searchMedicaments(String text) async {

    List<String> mots = text.split(" ");

    List<String> produits = [];

    for (var m in mots) {
      if (m.length > 3) {
        produits.add(m);
      }
    }

    final res = await ApiService.get(
      'scanner/search.php?produits=${produits.join(",")}',
    );

    setState(() {
      resultats = res['data'] ?? [];
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scanner Ordonnance"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: openCamera,
            icon: const Icon(Icons.camera_alt),
            label: const Text("Scanner ordonnance"),
          ),

          const SizedBox(height: 20),

          if (loading)
            const CircularProgressIndicator(),

          if (image != null)
            Image.file(image!, height: 200),

          Expanded(
            child: ListView.builder(
              itemCount: resultats.length,
              itemBuilder: (context, index) {

                final p = resultats[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_pharmacy),
                    title: Text(p['pharmacie']),
                    subtitle: Text(
                      "${p['distance']} km - ${p['produits']}",
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}