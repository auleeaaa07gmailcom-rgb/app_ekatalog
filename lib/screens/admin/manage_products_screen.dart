import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../providers/catalog_provider.dart';
import '../../models/product.dart';
import '../../widgets/product_image.dart';

class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  Future<String?> _pickImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image == null) return null;

    // Simpan ke direktori aplikasi secara lokal
    final directory = await getApplicationDocumentsDirectory();
    final String fileName = path.basename(image.path);
    final String localPath = '${directory.path}/$fileName';
    
    await File(image.path).copy(localPath);
    return localPath;
  }

  void _showProductForm(BuildContext context, [Product? product]) {
    final nameController = TextEditingController(text: product?.nama ?? '');
    final priceController = TextEditingController(text: product?.harga.toString() ?? '');
    final categoryController = TextEditingController(text: product?.kategori ?? 'Sayuran Hijau');
    final descController = TextEditingController(text: product?.deskripsi ?? '');
    final stockController = TextEditingController(text: product?.stok.toString() ?? '');
    String currentImagePath = product?.gambar ?? 'https://images.unsplash.com/photo-1540148426945-6cf22a6b2383?q=80&w=500&auto=format&fit=crop';

    Future.delayed(Duration.zero, () {
      if (!context.mounted) return;
      
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => StatefulBuilder(
          builder: (sctx, setModalState) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                    left: 20,
                    right: 20,
                    top: 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(
                          product == null ? "Tambah Produk" : "Edit Produk",
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        // Preview Gambar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ProductImage(
                            imagePath: currentImagePath,
                            width: 150,
                            height: 150,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final newPath = await _pickImage(context);
                            if (newPath != null) {
                              setModalState(() {
                                currentImagePath = newPath;
                              });
                            }
                          },
                          icon: const Icon(Icons.image, color: Color(0xFF2E7D32)),
                          label: const Text("Pilih Gambar dari Galeri", style: TextStyle(color: Color(0xFF2E7D32))),
                        ),
                        const SizedBox(height: 10),
                        TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Produk")),
                        TextField(controller: priceController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
                        TextField(controller: categoryController, decoration: const InputDecoration(labelText: "Kategori")),
                        TextField(controller: descController, decoration: const InputDecoration(labelText: "Deskripsi")),
                        TextField(controller: stockController, decoration: const InputDecoration(labelText: "Stok"), keyboardType: TextInputType.number),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              if (nameController.text.isEmpty || priceController.text.isEmpty) return;
                              
                              final newProduct = Product(
                                id: product?.id ?? DateTime.now().toString(),
                                nama: nameController.text,
                                harga: double.tryParse(priceController.text) ?? 0,
                                kategori: categoryController.text,
                                deskripsi: descController.text,
                                stok: int.tryParse(stockController.text) ?? 0,
                                gambar: currentImagePath,
                              );
                              
                              final catalog = Provider.of<CatalogProvider>(context, listen: false);
                              if (product == null) {
                                catalog.addProduct(newProduct);
                              } else {
                                catalog.updateProduct(newProduct);
                              }
                              Navigator.pop(ctx);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32), 
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text("Simpan Produk", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = Provider.of<CatalogProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Manajemen Produk")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductForm(context),
        backgroundColor: const Color(0xFF2E7D32),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView.builder(
            itemCount: catalog.products.length,
            itemBuilder: (ctx, i) {
              final product = catalog.products[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ProductImage(
                      imagePath: product.gambar, 
                      width: 60, 
                      height: 60,
                    ),
                  ),
                  title: Text(product.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Rp ${product.harga.toInt()} | Stok: ${product.stok}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showProductForm(context, product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (dctx) => AlertDialog(
                              title: const Text("Hapus Produk"),
                              content: Text("Yakin ingin menghapus ${product.nama}?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dctx), child: const Text("Batal")),
                                ElevatedButton(
                                  onPressed: () {
                                    Provider.of<CatalogProvider>(context, listen: false).deleteProduct(product.id);
                                    Navigator.pop(dctx);
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                  child: const Text("Hapus"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
