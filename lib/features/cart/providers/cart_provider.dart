// providers/cart_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/shared/providers/api_provider.dart';
import '../models/cart.dart';
import '../repository/cart_repository.dart';
import '../service/cart_service.dart';


final cartServiceProvider = Provider<CartService>((ref){
  final apiService = ref.watch(apiServiceProvider);
  return CartService(apiService);
} );

final cartRepositoryProvider =
Provider<CartRepository>((ref) => CartRepository(ref.read(cartServiceProvider)));

final cartProvider = FutureProvider.autoDispose<Cart>((ref) async {
  return ref.read(cartRepositoryProvider).fetchCart();
});

final cartActionProvider = Provider<CartRepository>((ref) {
  return ref.read(cartRepositoryProvider);
});

final cartCountProvider = FutureProvider<int>((ref) async {
  final cart = await ref.read(cartRepositoryProvider).fetchCart();
  return cart.items.length; // assuming Cart has items list
});
