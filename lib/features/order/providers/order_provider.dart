import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/shared/providers/api_provider.dart';
import '../models/order_request.dart';
import '../repository/order_repository.dart';
import '../service/order_service.dart';

// Service
final orderServiceProvider = Provider((ref) => OrderService(ref.read(apiServiceProvider)));

// Repository
final orderRepositoryProvider = Provider((ref) => OrderRepository(ref.read(orderServiceProvider)));

final orderProvider = StateNotifierProvider<OrderNotifier, AsyncValue<Map<String, dynamic>>>(
      (ref) => OrderNotifier(ref.read(orderRepositoryProvider)),
);

class OrderNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final OrderRepository _repo;

  OrderNotifier(this._repo) : super(const AsyncData({}));

  Future<void> submitOrder(OrderRequest request) async {
    state = const AsyncLoading();
    try {
      final response = await _repo.submitOrder(request);
      if (response.success) {
        state = AsyncData(response.data ?? {});
      } else {
        state = AsyncError(response.message, StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}