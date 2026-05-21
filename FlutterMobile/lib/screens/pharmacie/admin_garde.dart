import 'package:flutter/material.dart';

class AdminGarde extends StatefulWidget {
  @override
  _AdminGardeState createState() => _AdminGardeState();
}

class _AdminGardeState extends State<AdminGarde> {

  bool isGarde = false;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text("Pharmacie de garde"),
      value: isGarde,
      onChanged: (val) {
        setState(() {
          isGarde = val;
        });

        // API à connecter
      },
    );
  }
}