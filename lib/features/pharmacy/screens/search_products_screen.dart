import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/models/search_response.dart';
import 'package:g_project/features/pharmacy/providers/pharmacy_providers.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';

class SearchProductsScreen extends ConsumerStatefulWidget {
  const SearchProductsScreen({super.key});

  @override
  ConsumerState<SearchProductsScreen> createState() =>
      _SearchProductsScreenState();
}

class _SearchProductsScreenState extends ConsumerState<SearchProductsScreen> {
  final TextEditingController _controller = TextEditingController();

  void _search() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      ref.read(searchQueryProvider.notifier).state = text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(searchResultProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('بحث عن دواء')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Field
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'اكتب اسم الدواء',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 20),

            // Search results
            Expanded(
              child: searchAsync.when(
                data: (result) => _buildResult(result),
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (err, _) => Center(
                      child: Text(
                        err.toString(),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(SearchResponseModel response) {
    return ListView(
      children: [
        const Text(
          'الدواء الرئيسي',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => ProductDetailsScreen(productId: response.product.id),
              ),
            );
          },
          child: ProductRowWidget(product: response.product),
        ),
        const SizedBox(height: 20),
        const Text(
          'بدائل الدواء',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          // مهم عشان جوه ListView
          physics: const NeverScrollableScrollPhysics(),
          // يمنع التمرير المتداخل
          itemCount: response.relatedProducts.length,
          itemBuilder: (context, index) {
            final product = response.relatedProducts[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(productId: product.id),
                  ),
                );
              },
              child: ProductRowWidget(product: product),
            );
          },
          separatorBuilder: (context, index) => const SizedBox(height: 10),
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
