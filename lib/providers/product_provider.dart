import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product_model.dart';

class ProductProvider with ChangeNotifier {
  final List<Product> _items = [];
  final _firestore = FirebaseFirestore.instance;

  List<Product> get items => [..._items];

  Future<void> fetchProducts() async {
    final snapshot = await _firestore.collection('products').get();
    _items.clear();
    for (var doc in snapshot.docs) {
      _items.add(Product.fromMap(doc.data(), doc.id));
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(Product product) async {
    final newStatus = !product.isFavorite;
    product.isFavorite = newStatus;
    notifyListeners();
    await _firestore
        .collection('products')
        .doc(product.id)
        .update({'isFavorite': newStatus});
  }
}
