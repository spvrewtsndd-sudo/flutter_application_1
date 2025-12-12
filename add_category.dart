import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCategoryPage extends StatefulWidget {
  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _parentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ангиллын жагсаалт")),
      body: Column(
        children: [
          // ===============================
          //         CATEGORY LIST
          // ===============================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("categories")
                  .orderBy("created", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Center(child: Text("Ангилал олдсонгүй"));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    var c = docs[i];
                    return ListTile(
                      title: Text(c["name"]),
                      subtitle: Text(c["parentId"] == null
                          ? "Root ангилал"
                          : "Дэд ангилал"),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => c.reference.delete(),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Divider(),

          // ===============================
          //      ADD CATEGORY FORM
          // ===============================
          Padding(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // CATEGORY NAME
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: "Ангиллын нэр"),
                    validator: (v) =>
                        v!.isEmpty ? "Нэр оруулна уу" : null,
                  ),
                  SizedBox(height: 12),

                  // PARENT CATEGORY DROPDOWN
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("categories")
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData)
                        return CircularProgressIndicator();

                      final categories = snapshot.data!.docs;

                      return DropdownButtonFormField<String>(
                        value: _parentId,
                        hint: Text("Parent ангилал (заавал биш)"),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text("Root ангилал"),
                          ),
                          ...categories.map(
                            (doc) => DropdownMenuItem(
                              value: doc.id,
                              child: Text(doc["name"]),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() {
                            _parentId = v;
                          });
                        },
                      );
                    },
                  ),
                  SizedBox(height: 12),

                  // ADD BUTTON
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await FirebaseFirestore.instance
                            .collection("categories")
                            .add({
                          "name": _nameController.text.trim(),
                          "parentId": _parentId,
                          "created": FieldValue.serverTimestamp(),
                        });

                        // INPUT CLEAR
                        _nameController.clear();
                        _parentId = null;

                        // ===============================
                        //           SUCCESS POPUP
                        // ===============================
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text("Амжилттай"),
                              content: Text("Ангилал амжилттай нэмэгдлээ!"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text("OK"),
                                )
                              ],
                            );
                          },
                        );

                        setState(() {});
                      }
                    },
                    child: Text("Нэмэх"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
