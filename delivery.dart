import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DeliveryPage extends StatelessWidget {
  final orders = FirebaseFirestore.instance.collection("orders");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Хүргэлтийн хэсэг")),
      body: StreamBuilder(
        stream: orders.where("status", isEqualTo: "pending").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty)
            return Center(child: Text("Х хүргэх захиалга алга"));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final o = docs[i];

              return Card(
                margin: EdgeInsets.all(12),
                child: ListTile(
                  leading: o["image"] != null
                      ? Image.network(o["image"], width: 50)
                      : Icon(Icons.inventory),
                  title: Text(o["productName"]),
                  subtitle: Text(
                    "Үнэ: ${o["price"]}₮\n"
                    "Тоо: ${o["qty"]}\n"
                    "Хэрэглэгч: ${o["customerName"]}\n"
                    "Утас: ${o["phone"]}\n"
                    "Хаяг: ${o["address"]}",
                  ),
                  trailing: ElevatedButton(
                    child: Text("Хүргэсэн"),
                    onPressed: () {
                      o.reference.update({"status": "delivered"});
                    },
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
