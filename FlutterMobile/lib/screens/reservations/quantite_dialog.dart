import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class QuantiteDialog extends StatefulWidget {
  final Map produit;

  const QuantiteDialog({super.key, required this.produit});

  @override
  State<QuantiteDialog> createState() => _QuantiteDialogState();
}

class _QuantiteDialogState extends State<QuantiteDialog> {
  int quantite = 1;
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    int price = int.tryParse(widget.produit['price'].toString()) ?? 0;
    int total = price * quantite;

    return AlertDialog(
      title: Text(widget.produit['nom'] ?? "Produit"),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Prix unitaire : $price FCFA"),

          SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: quantite > 1
                    ? () => setState(() => quantite--)
                    : null,
                icon: Icon(Icons.remove),
              ),

              Text("$quantite", style: TextStyle(fontSize: 18)),

              IconButton(
                onPressed: () => setState(() => quantite++),
                icon: Icon(Icons.add),
              ),
            ],
          ),

          SizedBox(height: 10),

          Text(
            "Total : $total FCFA",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),

      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          child: Text("Annuler"),
        ),

        ElevatedButton(
          onPressed: () async {
            try {
final res = await ApiService.post(
      "reservations/reservation.php", {
                    "user_id": 1,
                    "produit_id": widget.produit['id'],
                    "pharmacie_id": widget.produit['pharmacie_id'],
                    "quantity": quantite,
                    "price": total,
                  });

              print("RES API => $res");

              if (res['status'] == "success") {
                Navigator.pop(context);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Réservation réussie")));

                Navigator.pushNamed(context, "/reservations");
              } else {
                Navigator.pop(context);

                if (res['type'] == "rupture") {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Rupture de stock")));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? "Erreur")),
                  );
                }
              }
            } catch (e) {
              print("ERROR => $e");

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Erreur réservation")));
            } finally {
              if (mounted) {
                setState(() => loading = false);
              }
            }
          },

          child: loading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text("Confirmer"),
        ),
      ],
    );
  }
}
