import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPage extends StatefulWidget {
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  Future updateQuantity(String docId, int change) async {
    final docRef = FirebaseFirestore.instance.collection("products").doc(docId);
    final doc = await docRef.get();
    if (!doc.exists) return;

    int currentQty = (doc['quantity'] ?? 1);
    int newQty = currentQty + change;
    if (newQty < 0) newQty = 0;

    await docRef.update({'quantity': newQty});
  }

  Future deleteProduct(String docId) async {
    await FirebaseFirestore.instance.collection("products").doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard")),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.displayName ?? "Admin"),
              accountEmail: Text(user?.email ?? ""),
              currentAccountPicture: CircleAvatar(child: Icon(Icons.admin_panel_settings)),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text("Нүүр хуудас"),
              onTap: () async {
                final result = await Navigator.pushNamed(context, '/dashboard');
                if (result == true) setState(() {});
              },
            ),
            ListTile(
              leading: Icon(Icons.add),
              title: Text("Бараа нэмэх"),
              onTap: () async {
                final result = await Navigator.pushNamed(context, '/addProduct');
                if (result == true) setState(() {});
              },
            ),
            ListTile(
              leading: Icon(Icons.category),
              title: Text("Ангилал нэмэх"),
              onTap: () async {
                final result = await Navigator.pushNamed(context, '/addCategory');
                if (result == true) setState(() {});
              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text("Logout"),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("products")
            .orderBy("created", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final products = snapshot.data!.docs;
          if (products.isEmpty) return Center(child: Text("Бараа байхгүй"));

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              var p = products[index];
              int qty = (p['quantity'] ?? 1);

              return Card(
                margin: EdgeInsets.only(bottom: 16),
                child: ListTile(
                  leading: Icon(Icons.shopping_bag, size: 50), // Зураггүй хувилбар
                  title: Text(p['name']),
                  subtitle: Text(
                      "Үнэ: ${p['price'] ?? '-'}₮\nАнгилал: ${p['categoryName'] ?? '-'}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove, color: Colors.red),
                        onPressed: () => updateQuantity(p.id, -1),
                      ),
                      Text("$qty"),
                      IconButton(
                        icon: Icon(Icons.add, color: Colors.green),
                        onPressed: () => updateQuantity(p.id, 1),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.black),
                        onPressed: () => deleteProduct(p.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
