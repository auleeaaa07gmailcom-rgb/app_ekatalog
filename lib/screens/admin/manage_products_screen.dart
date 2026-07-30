import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../models/product.dart';

class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  void _showProductForm(BuildContext context, [Product? product]) {
    final nameController = TextEditingController(text: product?.nama ?? '');
    final priceController = TextEditingController(text: product?.harga.toString() ?? '');
    final categoryController = TextEditingController(text: product?.kategori ?? 'Sayuran Hijau');
    final descController = TextEditingController(text: product?.deskripsi ?? '');
    final stockController = TextEditingController(text: product?.stok.toString() ?? '');
    final imgController = TextEditingController(text: product?.gambar ?? 'https://images.unsplash.com/photo-1540148426945-6cf22a6b2383?q=80&w=500&auto=format&fit=crop');

    // Menggunakan Future.delayed agar navigasi tidak bentrok dengan event mouse yang sedang berjalan
    Future.delayed(Duration.zero, () {
      if (!context.mounted) return;
      
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => GestureDetector(
          onTap: () => Navigator.pop(ctx), // Menutup jika area luar diklik
          child: Container(
            color: Colors.black.withOpacity(0.01), // Penahan klik transparan
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {}, // Mencegah penutupan saat area form diklik
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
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
                          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Produk")),
                          TextField(controller: priceController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
                          TextField(controller: categoryController, decoration: const InputDecoration(labelText: "Kategori")),
                          TextField(controller: descController, decoration: const InputDecoration(labelText: "Deskripsi")),
                          TextField(controller: stockController, decoration: const InputDecoration(labelText: "Stok"), keyboardType: TextInputType.number),
                          TextField(controller: imgController, decoration: const InputDecoration(labelText: "URL Gambar")),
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
                                  gambar: imgController.text,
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
                    child: Image.network(
                      product.gambar, 
                      width: 60, 
                      height: 60, 
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 40),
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
