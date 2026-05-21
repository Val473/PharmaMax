import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),

      // APP BAR
      appBar: AppBar(
        backgroundColor: Color(0xFF27AE60),
        elevation: 0,
        title: Text("PharmaMax", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.notifications),
                Positioned(
                  right: 0,
                  child: CircleAvatar(radius: 6, backgroundColor: Colors.red),
                ),
              ],
            ),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications');
            },
          ),

          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),

          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: Icon(Icons.person, color: Color(0xFF27AE60)),
                onPressed: () {
                  Navigator.pushNamed(context, '/profile');
                },
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SEARCH
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Rechercher un médicament...",
                    border: InputBorder.none,
                    icon: Icon(Icons.search),
                  ),
                ),
              ),
            ),

            // ACTIONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  actionButton(
                    context,
                    Icons.medication,
                    "Médic.",
                    '/produits',
                  ),
                  actionButton(
                    context,
                    Icons.local_pharmacy,
                    "Pharm.",
                    '/pharmacies',
                  ),
                  actionButton(context, Icons.favorite, "Favoris", '/favoris'),
                  actionButton(context, Icons.nightlight, "Garde", '/garde'),
                  actionButton(
                    context,
                    Icons.document_scanner,
                    "Scanner",
                    '/scanner',
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // PHARMACIES
            sectionTitle("Liste des pharmacies proches"),
            horizontalList(),

            // PRODUITS
            sectionTitle("Produits populaires"),
            horizontalList(),

            // GARDE
            sectionTitle("Pharmacies de garde"),
            horizontalList(),
          ],
        ),
      ),
    );
  }

  // ACTION BUTTON
  Widget actionButton(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Color(0xFF27AE60).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: Color(0xFF27AE60)),
          ),
          SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // LISTE HORIZONTALE
  Widget horizontalList() {
    return Container(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            width: 160,
            margin: EdgeInsets.only(left: 15),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.local_pharmacy, color: Color(0xFF27AE60)),
                SizedBox(height: 10),
                Text("Pharmacie St Valdex"),
                Text("Cotonou", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        },
      ),
    );
  }
}
