// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:flutter_paymob_egypt/flutter_paymob_egypt.dart';
//
// void main() {
//   runApp(const FlutterPaymobDemo());
// }
//
// class FlutterPaymobDemo extends StatelessWidget {
//   const FlutterPaymobDemo({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       title: 'Flutter Paymob Demo',
//       debugShowCheckedModeBanner: false,
//       home: FluterPaymobEgypt(),
//     );
//   }
// }
//
// class FluterPaymobEgypt extends StatelessWidget {
//   const FluterPaymobEgypt({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.blue,
//         title: const Text("Paymob Integration"),
//       ),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(
//                 builder:
//                     (BuildContext context) => FlutterPaymobPayment(
//                       cardInfo: CardInfo(
//                         apiKey: "YOUR_API_KEY", // غيّريها بمفتاحك
//                         iframesID: '905590',
//                         integrationID: '5004668',
//                       ),
//                       totalPrice: 100.00, // بالسعر بالجنيه المصري
//                       billingData: BillingData(
//                         email: "user@email.com",
//                         firstName: "Rana",
//                         lastName: "Waleed",
//                         phoneNumber: "01000000000",
//                         apartment: "5",
//                         floor: "2",
//                         street: "Street Name",
//                         building: "10",
//                         city: "Cairo",
//                         country: "EG", // يجب أن يكون ISO Code: EG
//                         state: "Cairo",
//                       ),
//                       items: [
//                         Item(
//                           name: "Product 1",
//                           amountCents: 10000, // يعني 100 جنيه
//                           quantity: 1,
//                           description: "Demo Product",
//                         ),
//                       ],
//                       successResult: (data) {
//                         log('✅ Payment Success: $data');
//                       },
//                       errorResult: (error) {
//                         log('❌ Payment Error: $error');
//                       },
//                     ),
//               ),
//             );
//           },
//           child: const Text('Pay with Paymob'),
//         ),
//       ),
//     );
//   }
// }
