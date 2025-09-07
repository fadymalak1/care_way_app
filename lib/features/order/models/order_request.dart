// models/order_request.dart
import 'order_item.dart';

class OrderRequest {
  final String paymentMethod;
  final double latitude;
  final double longitude;
  final double totalPrice;
  final Map<String, dynamic> userInfo;
  final List<OrderItem> items;
  final String? paymobOrderId;
  final String? paymentStatus;

  OrderRequest({
    required this.paymentMethod,
    required this.latitude,
    required this.longitude,
    required this.totalPrice,
    required this.userInfo,
    required this.items,
    this.paymobOrderId,
    this.paymentStatus,
  });

  Map<String, dynamic> toJson() {
    if (paymentMethod == "cash") {
      return {
        "name": userInfo["name"],
        "phone": userInfo["phone"],
        "address": userInfo["address"],
        "latitude": latitude,
        "longitude": longitude,
      };
    } else {
      return {
        "name": "${userInfo["first_name"]} ${userInfo["last_name"]}",
        "phone": userInfo["phone"],
        "latitude": latitude,
        "longitude": longitude,
        "payment_status": paymentStatus ?? "completed",
        "paymob_order_id": paymobOrderId ?? "",
      };
    }
  }
}
