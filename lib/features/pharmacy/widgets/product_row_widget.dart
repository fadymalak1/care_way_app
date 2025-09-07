// features/pharmacy/widgets/product_row_widget.dart

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/shared/services/toast_manager.dart';

class ProductRowWidget extends ConsumerWidget {
  const ProductRowWidget({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = int.parse(product.quantity) > 0;

    return Card(
      elevation: 3,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child:
                  product.image.startsWith('http')
                      ? Image.network(
                        product.image,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          log(stackTrace.toString());
                          return const Icon(Icons.image_not_supported);
                        },
                      )
                      : Image.asset(
                        product.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.image_not_supported);
                        },
                      ),
            ),
            const SizedBox(width: 16),

            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${product.price} ج.م',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF11699C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    available ? 'المتبقي: ${product.quantity}' : 'غير متاح',
                    style: TextStyle(
                      fontSize: 14,
                      color: available ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            // Add to Cart Button
            if (available)
              IconButton(
                onPressed: () async {
                  try {
                    await ref.read(cartActionProvider).addItem(product.id, 1);

                    // بعد الإضافة نجح
                    ref.invalidate(cartCountProvider);
                    ToastManager.showSuccess(
                      context,
                      "تمت إضافة المنتج إلى العربة ✅",
                    );
                  } catch (e) {
                    // لو حصل خطأ (جاي من السيرفر أو غيره)
                    ToastManager.showError(context, "خطأ: ${e.toString()}");
                  }
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC777),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add_shopping_cart,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
