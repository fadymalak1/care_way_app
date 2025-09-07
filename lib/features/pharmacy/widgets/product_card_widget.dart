import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/shared/services/toast_manager.dart';

class ProductCardWidget extends ConsumerWidget {
  final Product product;

  const ProductCardWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasDiscount = false;
    final available = int.parse(product.quantity) > 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(productId: product.id),
          ),
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.symmetric(horizontal: 5,vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF11699C).withOpacity(0.7),
              blurRadius: 3,
              spreadRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

                ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: SizedBox(
                    height: 80,
                    child:
                        product.image.startsWith('http')
                            ? Image.network(
                              product.image,
                              fit: BoxFit.contain,
                              width: double.infinity,
                            )
                            : Image.asset(
                              product.image,
                              fit: BoxFit.contain,
                              width: double.infinity,
                            ),
                  ),
                ),

              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),

              Text(
                available ? "متوفر" : "غير متوفر",
                style: TextStyle(
                  color: available ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  SizedBox(width: 5,),
                  Text(
                    "${double.parse(product.price).toStringAsFixed(0)} جنيه",
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  if (available)
                    CircleAvatar(
                      backgroundColor: Color(0xFF11699C),
                      child: IconButton(
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        color: Colors.white,
                        onPressed:()async{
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
                            ToastManager.showWarning(context, "خطأ: ${e.toString()}");
                          }
                        },
                      ),
                    ),

                ],
              ),


            ],
          ),
        ),
      ),
    );
  }
}
