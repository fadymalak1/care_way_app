import 'package:flutter/material.dart';
import 'package:flutter_paymob_egypt/flutter_paymob_egypt.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/order/models/order_request.dart';
import 'package:g_project/features/order/providers/order_provider.dart';

class PaymobScreen extends ConsumerWidget {
  const PaymobScreen({super.key,required this.totalPrice,required this.request});
  final double totalPrice;
  final OrderRequest request;

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    return  FlutterPaymobPayment(
      cardInfo: CardInfo(
        apiKey: "ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TVRBeU9EY3pNaXdpYm1GdFpTSTZJbWx1YVhScFlXd2lmUS43VkRSZGdJVkV4by1uTGI4UXpQbVl3SWpNdXJ6YllqYWhYaldDX2VLTTc0RjJfU1N1RGNPYnN4ZEtnT01LckNHUWhmSUJKZTBNTFhyd2FvTVp2TVBWZw==", // ضع الـ API Key من Paymob
        iframesID: "905590", // iframe id
        integrationID: "5004668", // integration id للـ online card
      ),
      totalPrice: totalPrice,
      successResult: (data) async {
        debugPrint("✅ Payment success: $data");
        // بعد الدفع الناجح → استدعاء الـ API
        await ref.read(orderProvider.notifier).submitOrder(request);
      },
      errorResult: (error) {
        debugPrint("❌ Payment failed: $error");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("فشل الدفع: $error")),
        );
      },
    );
  }
}
