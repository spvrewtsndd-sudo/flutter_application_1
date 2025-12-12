import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderListPage extends StatefulWidget {
  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final orders = FirebaseFirestore.instance.collection("orders");

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Захиалгын жагсаалт"),
        bottom: TabBar(
          controller: tabController,
          tabs: [
            Tab(text: "Очих"),
            Tab(text: "Хүргэсэн"),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [
          buildOrders("pending"),
          buildOrders("delivered"),
        ],
      ),
    );
  }

  Widget buildOrders(String status) {
    return StreamBuilder(
      stream: orders.where("status", isEqualTo: status).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return Center(child: CircularProgressIndicator());

        final data = snapshot.data!.docs;

        if (data.isEmpty)
          return Center(child: Text("Захиалга алга"));

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, i) {
            final o = data[i];

            return Card(
              margin: EdgeInsets.all(10),
              child: ListTile(
                leading: o["image"] != null
                    ? Image.network(o["image"], width: 55)
                    : Icon(Icons.shopping_bag),
                title: Text(o["productName"]),
                subtitle: Text(
                  "Үнэ: ${o["price"]}₮\n"
                  "Тоо: ${o["qty"]}\n"
                  "Хэрэглэгч: ${o["customerName"]}\n"
                  "Утас: ${o["phone"]}\n"
                  "Хаяг: ${o["address"]}",
                ),
                trailing: status == "pending"
                    ? IconButton(
                        icon: Icon(Icons.check_circle, color: Colors.green),
                        onPressed: () {
                          /// ➜ Хүргэсэн болгож өөрчлөх
                          o.reference.update({"status": "delivered"});
                        },
                      )
                    : Icon(Icons.check, color: Colors.green),
              ),
            );
          },
        );
      },
    );
  }
}
