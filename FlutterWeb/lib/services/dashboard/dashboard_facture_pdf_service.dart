import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class FacturePdfService {

  static Future<void> generateAndDownload({
    required Map<String, dynamic> commande,
    required List produits,
    required double total,
  }) async {

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {

          return pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.start,
            children: [

              // =========================
              // HEADER
              // =========================

              pw.Text(
                "FACTURE PHARMAX",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                "Pharmacie: ${commande["pharmacie_nom"]}",
              ),

              pw.Text(
                "Client: ${commande["prenom"]} ${commande["nom"]}",
              ),

              pw.Text(
                "Téléphone: ${commande["telephone"] ?? ""}",
              ),

              pw.SizedBox(height: 20),

              pw.Divider(),

              // =========================
              // PRODUITS
              // =========================

              pw.Table.fromTextArray(
                headers: [
                  "Produit",
                  "Qté",
                  "Prix",
                  "Total"
                ],
                data: produits.map((p) {
                  final lineTotal =
                      p["quantity"] * p["prix"];

                  return [
                    p["nom"],
                    p["quantity"].toString(),
                    "${p["prix"]}",
                    "$lineTotal"
                  ];
                }).toList(),
              ),

              pw.SizedBox(height: 20),

              pw.Divider(),

              // =========================
              // TOTAL
              // =========================

              pw.Text(
                "TOTAL : $total FCFA",
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async =>
          pdf.save(),
    );
  }
}