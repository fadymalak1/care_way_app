import 'package:dio/dio.dart';
import 'package:g_project/core/api_constants.dart';
import 'package:g_project/features/pharmacy/models/search_response.dart';
import 'package:g_project/shared/services/api_service.dart';

class PharmacyService {
  final ApiService apiService;

  PharmacyService({required this.apiService});

  Future<List<Map<String, dynamic>>> getMedicines() async {
    try {
      final res = await apiService.get(ApiConstants.medicines);
      return List<Map<String, dynamic>>.from(res.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getMainCategories() async {
    try {
      final res = await apiService.get(ApiConstants.mainCategories);
      return List<Map<String, dynamic>>.from(res.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSubCategories(int categoryId) async {
    try {
      final res = await apiService.get("${ApiConstants.subCategories}/$categoryId/subcategories");
      return List<Map<String, dynamic>>.from(res.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }


  Future<List<Map<String, dynamic>>> getProducts(int categoryId, {int? subCategoryId}) async {
    try {
      final res = await apiService.get(
        "${ApiConstants.products}/$categoryId/products",
        queryParameters: {
          if (subCategoryId != null) "subcategory_id": subCategoryId,
        },
      );

      print("🔵 Full API Response: ${res.data}");

      final products = res.data['data'];
      print("🟢 Extracted products count: ${products.length}");

      return List<Map<String, dynamic>>.from(products);
    } on DioException catch (e) {
      print("🔴 DioException: ${e.response?.data}");
      throw _handleError(e);
    }
  }


  Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final res = await apiService.get(ApiConstants.banners);
      return List<Map<String, dynamic>>.from(res.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  Future<Map<String, dynamic>> getProductById(int productId) async {
    final response = await apiService.get('/medicines/$productId');
    return Map<String, dynamic>.from(response.data['data']);
  }

  Future<Map<String, dynamic>> searchProductByName(String name) async {
    final response = await apiService.get("products/by-name?name=$name");

    // لو الريسبونس فيه status=true
    if (response.data['status'] == true) {
      // ارجع كل البيانات اللي محتاجها
      return Map<String, dynamic>.from(response.data);
    } else {
      throw Exception(response.data['message'] ?? 'حدث خطأ في البحث');
    }
  }


  Exception _handleError(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      return Exception(data['message'] ?? "Unknown error");
    }
    return Exception(e.message ?? "Network Error");
  }
}
