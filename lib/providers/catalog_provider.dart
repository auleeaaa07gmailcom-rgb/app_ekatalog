import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../data/dummy_data.dart';

class CatalogProvider with ChangeNotifier {
  List<Product> _products = [];

  CatalogProvider() {
    _products = [...DummyData.products];
    // Mulai proses lokalisasi gambar di latar belakang
    _localizeInitialImages();
  }

  List<Product> get products => [..._products];

  // Fungsi untuk mengunduh gambar dari link internet ke storage lokal
  Future<void> _localizeInitialImages() async {
    final directory = await getApplicationDocumentsDirectory();
    bool hasChanged = false;

    for (int i = 0; i < _products.length; i++) {
      final product = _products[i];
      
      // Jika gambar masih berupa link internet
      if (product.gambar.startsWith('http')) {
        try {
          final String fileName = 'prod_${product.id}.jpg';
          final String localPath = '${directory.path}/$fileName';
          final File file = File(localPath);

          // Jika file belum ada di storage lokal, unduh dulu
          if (!file.existsSync()) {
            final response = await http.get(Uri.parse(product.gambar));
            if (response.statusCode == 200) {
              await file.writeAsBytes(response.bodyBytes);
            }
          }

          // Perbarui path gambar ke lokal jika file sudah tersedia
          if (file.existsSync()) {
            _products[i] = Product(
              id: product.id,
              nama: product.nama,
              harga: product.harga,
              kategori: product.kategori,
              deskripsi: product.deskripsi,
              stok: product.stok,
              gambar: localPath,
            );
            hasChanged = true;
          }
        } catch (e) {
          debugPrint('Gagal mendownload gambar untuk ${product.nama}: $e');
        }
      }
    }

    if (hasChanged) {
      notifyListeners();
    }
  }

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
