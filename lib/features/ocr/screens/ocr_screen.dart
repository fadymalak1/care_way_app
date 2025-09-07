import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/ocr/widgets/medicine_list_widget.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/ocr_provider.dart';
import '../providers/medicine_provider.dart';

class OcrScreen extends ConsumerStatefulWidget {
  final File image;

  const OcrScreen({super.key, required this.image});

  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> {
  @override
  Widget build(BuildContext context) {
    final ocrAsync = ref.watch(ocrProvider(widget.image));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("الادوية في الروشتة"),
        centerTitle: true,
      ),
      body: ocrAsync.when(
        data: (lines) {
          final medicineAsync = ref.watch(medicineProvider(lines));
          return medicineAsync.when(
            data: (meds) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListView.separated(
                  itemCount: meds.length,
                  separatorBuilder:
                      (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => ProductDetailsScreen(
                                  productId: meds[index].id,
                                ),
                          ),
                        );
                      },
                      child: ProductRowWidget(product: meds[index]),
                    );
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text("Error: $e")),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }
}
