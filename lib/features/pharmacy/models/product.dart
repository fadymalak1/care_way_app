// models/medicine_model.dart
class Product {
  final int id;
  final String name;
  final String description;
  final String price;
  final String quantity;
  final String? activeIngredient;
  final String status;
  final String image;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    required this.activeIngredient,
    required this.status,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: json['price'] as String? ?? '0',
      quantity: json['quantity'] as String? ?? '0',
      activeIngredient: json['active_ingredient'] as String? ?? '',
      status: json['status'] as String? ?? '1',
      image: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'active_ingredient': activeIngredient,
      'status': status,
      'image': image,
    };
  }
}
