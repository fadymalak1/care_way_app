// import 'package:flutter/material.dart';
// import 'package:g_project/features/cart/models/cart_item.dart';
// import 'package:g_project/pay/order_confirmation_screen.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// class CheckoutScreen extends StatefulWidget {
//   final List<CartItem> cartItems;
//   final double totalPrice;
//
//   const CheckoutScreen({
//     super.key,
//     required this.cartItems,
//     required this.totalPrice,
//   });
//
//   @override
//   State<CheckoutScreen> createState() => _CheckoutScreenState();
// }
//
// enum PaymentMethod { cash, visa }
//
// class _CheckoutScreenState extends State<CheckoutScreen> {
//   PaymentMethod? _method;
//   final formKey = GlobalKey<FormState>();
//   Position? location;
//   bool loadingLocation = false;
//
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _addressController = TextEditingController();
//
//   final TextEditingController _firstNameController = TextEditingController();
//   final TextEditingController _lastNameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _cityController = TextEditingController();
//   final TextEditingController _countryController = TextEditingController();
//   final TextEditingController _streetController = TextEditingController();
//   final TextEditingController _buildingController = TextEditingController();
//   final TextEditingController _floorController = TextEditingController();
//   final TextEditingController _apartmentController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }
//
//   Future<void> _loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     final userJson = prefs.getString("user");
//     if (userJson != null) {
//       final user = json.decode(userJson);
//       setState(() {
//         _nameController.text = user["name"] ?? "";
//         _firstNameController.text = user["name"]?.split(" ").first ?? "";
//         _lastNameController.text =
//             user["name"]?.split(" ").skip(1).join(" ") ?? "";
//         _emailController.text = user["email"] ?? "";
//         _phoneController.text = user["phone"] ?? "";
//         _addressController.text = user["address"] ?? "";
//       });
//     }
//   }
//
//   Future<void> _sendLocationToField() async {
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         await Geolocator.openLocationSettings();
//         return;
//       }
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied ||
//             permission == LocationPermission.deniedForever) {
//           return;
//         }
//       }
//
//       final position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//         timeLimit: Duration(seconds: 10),
//       );
//
//       setState(() {
//         location = position;
//       });
//
//       await _fillAddressFromLocation();
//     } catch (e) {
//       debugPrint("❌ خطأ في تحديد الموقع: $e");
//     }
//   }
//
//   Future<void> _fillAddressFromLocation() async {
//     if (location == null) return;
//
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         location!.latitude,
//         location!.longitude,
//       );
//
//       if (placemarks.isNotEmpty) {
//         final placemark = placemarks.first;
//         setState(() {
//           _cityController.text = placemark.administrativeArea ?? '';
//           _streetController.text = placemark.street ?? '';
//           _countryController.text = placemark.country ?? '';
//         });
//       }
//     } catch (e) {
//       debugPrint("❌ فشل في جلب العنوان: $e");
//     }
//   }
//
//   void _submitOrder() async {
//     if (!formKey.currentState!.validate()) return;
//     if (location == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("يجب تحديد الموقع")));
//       return;
//     }
//
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString("token");
//     if (token == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("لم يتم تسجيل الدخول")));
//       return;
//     }
//
//     final headers = {
//       "Authorization": "Bearer $token",
//       "Content-Type": "application/json",
//       "Accept": "application/json",
//     };
//
//     final body = {
//       "payment_method": _method == PaymentMethod.cash ? "cash" : "visa",
//       "total_price": widget.totalPrice,
//       "latitude": location!.latitude,
//       "longitude": location!.longitude,
//       "items":
//           widget.cartItems.map((item) {
//             return {
//               "product_id": item.id,
//               "quantity": item.quantity,
//               "price": item.price,
//             };
//           }).toList(),
//       if (_method == PaymentMethod.cash) ...{
//         "name": _nameController.text,
//         "phone": _phoneController.text,
//         "address": _addressController.text,
//       } else ...{
//         "first_name": _firstNameController.text,
//         "last_name": _lastNameController.text,
//         "email": _emailController.text,
//         "phone": _phoneController.text,
//         "country": _countryController.text,
//         "city": _cityController.text,
//         "street": _streetController.text,
//         "building": _buildingController.text,
//         "floor": _floorController.text,
//         "apartment": _apartmentController.text,
//       },
//     };
//
//     try {
//       final res = await http.post(
//         Uri.parse("http://back.stoneempireegypt.com/api/order/cash"),
//         headers: headers,
//         body: json.encode(body),
//       );
//
//       if (res.statusCode == 200 || res.statusCode == 201) {
//         final responseData = json.decode(res.body);
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder:
//                 (_) => OrderConfirmationScreen(
//                   orderId: responseData['order_id'].toString(),
//                   totalPrice: widget.totalPrice,
//                   method: _method == PaymentMethod.cash ? "cash" : "visa",
//                 ),
//           ),
//         );
//       } else {
//         debugPrint("❌ فشل إنشاء الطلب: ${res.body}");
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("فشل في إرسال الطلب")));
//       }
//     } catch (e) {
//       debugPrint("❌ خطأ أثناء إرسال الطلب: $e");
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("حصل خطأ: $e")));
//     }
//   }
//
//   Widget _buildMethodButton(String label, IconData icon, PaymentMethod method) {
//     final isSelected = _method == method;
//     return Expanded(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
//         child: ElevatedButton.icon(
//           icon: Icon(icon, size: 25, color: Color(0xFF11699C)),
//           label: Text(
//             label,
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
//           ),
//           style: ElevatedButton.styleFrom(
//             backgroundColor:
//                 isSelected ? const Color(0xFFFFCC89) : Colors.white,
//             foregroundColor: Color(0xFF11699C),
//             side: const BorderSide(color: Color(0xFF11699C)),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//             ),
//           ),
//           onPressed: () => setState(() => _method = method),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//     String label,
//     IconData icon,
//     TextEditingController controller, {
//     bool isRequired = true,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         textAlign: TextAlign.right,
//         validator:
//             isRequired
//                 ? (val) => val == null || val.isEmpty ? "هذا الحقل مطلوب" : null
//                 : null,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           backgroundColor: const Color(0xf7ffffff),
//           elevation: 0,
//           leading: IconButton(
//             onPressed: () => Navigator.of(context).pop(),
//             icon: const Icon(Icons.cancel_sharp, color: Color(0xFF11699C)),
//           ),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               SizedBox(height: 20),
//               Text(
//                 "اختر طريقة الدفع:",
//                 style: TextStyle(
//                   fontSize: 21,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF11699C),
//                 ),
//               ),
//               SizedBox(height: 20),
//               Row(
//                 children: [
//                   _buildMethodButton("كاش", Icons.money, PaymentMethod.cash),
//                   SizedBox(width: 10),
//                   _buildMethodButton(
//                     "فيزا",
//                     Icons.credit_card,
//                     PaymentMethod.visa,
//                   ),
//                 ],
//               ),
//               SizedBox(height: 16),
//               if (_method != null) Expanded(child: _buildForm()),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildForm() {
//     return Form(
//       key: formKey,
//       child: ListView(
//         children: [
//           if (_method == PaymentMethod.cash) ...[
//             _buildTextField("الاسم", Icons.person, _nameController),
//             _buildTextField("رقم الهاتف", Icons.phone, _phoneController),
//             _buildTextField(
//               "العنوان",
//               Icons.home,
//               _addressController,
//               isRequired: false,
//             ),
//           ] else ...[
//             _buildTextField("الاسم الأول", Icons.person, _firstNameController),
//             _buildTextField("الاسم الأخير", Icons.person, _lastNameController),
//             _buildTextField("البريد الإلكتروني", Icons.email, _emailController),
//             _buildTextField("رقم الهاتف", Icons.phone, _phoneController),
//           ],
//           SizedBox(height: 10),
//           Row(
//             children: [
//               IconButton(
//                 onPressed: () async {
//                   setState(() => loadingLocation = true);
//                   await _sendLocationToField();
//                   setState(() => loadingLocation = false);
//                 },
//                 icon: Icon(Icons.my_location, size: 30),
//                 tooltip: "تحديد موقعي",
//               ),
//               Expanded(
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Color(0xFF11699C)),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Text(
//                     location != null
//                         ? 'موقعي: ${location!.latitude.toStringAsFixed(5)}, ${location!.longitude.toStringAsFixed(5)}'
//                         : 'لم يتم تحديد الموقع بعد',
//                     style: TextStyle(fontSize: 14),
//                   ),
//                 ),
//               ),
//               if (location != null)
//                 IconButton(
//                   icon: Icon(
//                     Icons.location_on_rounded,
//                     color: Color(0xFF11699C),
//                     size: 30,
//                   ),
//                   tooltip: "عرض على الخريطة",
//                   onPressed: () {
//                     final url =
//                         'https://www.google.com/maps/search/?api=1&query=${location!.latitude},${location!.longitude}';
//                     launchUrl(Uri.parse(url));
//                   },
//                 ),
//             ],
//           ),
//           SizedBox(height: 20),
//           if (_method == PaymentMethod.visa) ...[
//             _buildTextField("الدولة", Icons.flag, _countryController),
//             _buildTextField("المحافظة", Icons.location_city, _cityController),
//             _buildTextField("العنوان", Icons.streetview, _streetController),
//             _buildTextField("المبنى", Icons.business, _buildingController),
//             _buildTextField("الطابق", Icons.stairs, _floorController),
//             _buildTextField(
//               "الشقة",
//               Icons.door_front_door,
//               _apartmentController,
//             ),
//           ],
//           ElevatedButton(
//             onPressed: _submitOrder,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Color(0xFF11699C),
//               padding: EdgeInsets.symmetric(vertical: 12),
//             ),
//             child: Text(
//               "تأكيد الطلب",
//               style: TextStyle(fontSize: 20, color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
