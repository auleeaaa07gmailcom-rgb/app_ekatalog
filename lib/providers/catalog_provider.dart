import 'package:flutter/material.dart';
import '../models/product.dart';
import '../data/dummy_data.dart';

class CatalogProvider with ChangeNotifier {
  List<Product> _products = [];

  CatalogProvider() {
    _products = [...DummyData.products];
  }

  List<Product> get products => [..._products];

  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(Product product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _products[index] = product;
      notifyListeners();
    }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  List<Product> getByCategory(String category) {
    if (category == 'Semua') return products;
    return _products.where((p) => p.kategori == category).toList();
  }
}
