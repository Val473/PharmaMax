import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminStock extends StatelessWidget {

  final produitId = TextEditingController();
  final stock = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(15),
      child: Column(
        children: [
          TextField(controller: produitId, decoration: InputDecoration(labelText: "ID produit")),
          TextField(controller: stock, decoration: InputDecoration(labelText: "Stock")),

          SizedBox(height: 20),

          ElevatedButton(
            onPressed: () async {
              final res = await ApiService.post('stock/add.php', {
                "pharmacie_id": 1,
                "produit_id": produitId.text,
                "stock": stock.text,
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(res['message'])),
              );
            },
            child: Text("Mettre à jour stock"),
          )
        ],
      ),
    );
  }
}