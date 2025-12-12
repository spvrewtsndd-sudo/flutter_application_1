import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductPage extends StatefulWidget {
  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  String? _categoryId;
  String? _categoryName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Бүтээгдэхүүн нэмэх")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // PRODUCT NAME
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Бүтээгдэхүүний нэр"),
                validator: (v) => v!.isEmpty ? "Нэр оруулна уу" : null,
              ),
              SizedBox(height: 12),

              // PRICE
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(labelText: "Үнэ"),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12),

              // QUANTITY
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(labelText: "Ширхэг"),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),

              // CATEGORY DROPDOWN
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection("categories").snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return CircularProgressIndicator();

                  final categories = snapshot.data!.docs;

                  return DropdownButtonFormField<String>(
                    value: _categoryId,
                    hint: Text("Ангилал сонгох"),
                    items: categories.map((doc) {
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(doc['name']),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() {
                        _categoryId = v;
                        _categoryName =
                            categories.firstWhere((e) => e.id == v)['name'];
                      });
                    },
                    validator: (v) => v == null ? "Сонгоно уу" : null,
                  );
                },
              ),
              SizedBox(height: 20),

              // SUBMIT BUTTON
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    int quantity =
                        int.tryParse(_quantityController.text.trim()) ?? 1;

                    await FirebaseFirestore.instance.collection("products").add({
                      'name': _nameController.text.trim(),
                      'price': _priceController.text.trim(),
                      'quantity': quantity,
                      'category': _categoryId,
                      'categoryName': _categoryName,
                      'created': FieldValue.serverTimestamp(),
                    });

                    // CLEAR INPUTS
                    _nameController.clear();
                    _priceController.clear();
                    _quantityController.text = '1';
                    _categoryId = null;
                    _categoryName = null;

                    // SUCCESS POPUP
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text("Амжилттай!"),
                          content: Text("Бүтээгдэхүүн амжилттай нэмэгдлээ."),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // popup хаах
                                Navigator.pop(context, true); // өмнөх хуудас руу буцах
                              },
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
    );
  }
}
