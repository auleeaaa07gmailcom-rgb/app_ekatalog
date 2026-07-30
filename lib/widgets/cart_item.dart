import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'product_image.dart';

class CartItemWidget extends StatelessWidget {
  final String productId;
  final CartItem cartItem;

  const CartItemWidget({
    super.key,
    required this.productId,
    required this.cartItem,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ProductImage(
                imagePath: cartItem.product.gambar,
                width: 70,
                height: 70,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartItem.product.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    "Rp ${cartItem.product.harga.toInt()}",
                    style: const TextStyle(color: Color(0xFF2E7D32)),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Provider.of<CartProvider>(context, listen: false).removeSingleItem(productId);
                  },
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                ),
                Text(
                  "${cartItem.quantity}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () {
                    Provider.of<CartProvider>(context, listen: false).addItem(cartItem.product);
                  },
                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2E7D32)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
