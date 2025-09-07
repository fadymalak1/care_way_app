import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/doctors/doctors_screen.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


class ClinicsItem {
  final int id; // ✅ أضفنا ID
  final String imagePath;
  final String title;

  ClinicsItem({required this.id, required this.imagePath, required this.title});
}

class ClinicsScreen extends StatefulWidget {
  const ClinicsScreen({super.key});

  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  File? _profileImage;
  String? token;

  TextEditingController searchController = TextEditingController();
  List<ClinicsItem> allItems = [];
  List<ClinicsItem> filteredItems = [];

  @override
  void initState() {
    super.initState();
    loadProfileImage();
    _loadToken();
    searchController.addListener(() {
      setState(() {});
    });
  }

  // دالة توحيد الحروف العربية
  String normalizeArabic(String text) {
    return text
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  Future<void> _loadToken() async {
    final _storage = StorageService();
    final savedToken =await  _storage.getToken();
    setState(() {
      token = savedToken;
    });

    if (token != null) {
      await fetchDepartments();
    }
  }

  Future<void> fetchDepartments() async {
    try {
      final response = await http.get(
        Uri.parse('http://back.stoneempireegypt.com/api/departments'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        setState(() {
          allItems =
              data
                  .map(
                    (dept) => ClinicsItem(
                  id: dept["id"], // ✅ نخزن ID
                  imagePath: dept["image_url"],
                  title: dept["name"],
                ),
              )
                  .toList();

          filteredItems = allItems;
        });
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Fetch error: $e");
    }
  }

  Future<void> loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path');
    if (savedPath != null && File(savedPath).existsSync()) {
      setState(() {
        _profileImage = File(savedPath);
      });
    }
  }

  PageRouteBuilder animatedRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return  Column(
      children: [

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 20),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0C344B).withOpacity(0.7),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
              borderRadius: BorderRadius.circular(30),
            ),
            child: TextFormField(
              controller: searchController,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: "....ابحث هنا",
                hintStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                  color: Color(0xFF848484),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.r),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: Icon(Icons.search, color: Color(0xFF11699C)),
                prefixIcon:
                searchController.text.isEmpty
                    ? null
                    : IconButton(
                  icon: Icon(
                    Icons.cancel_sharp,
                    color: Color(0xFF11699C),
                  ),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      filteredItems = allItems;
                    });
                  },
                ),
              ),
              onChanged: (value) {
                setState(() {
                  final query = normalizeArabic(value);
                  filteredItems =
                      allItems
                          .where(
                            (item) =>
                            normalizeArabic(item.title).contains(query),
                      )
                          .toList();
                });
              },
            ),
          ),
        ),

        Expanded(
          child:
          allItems.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 10,
            ),
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: 0.85,
            children:
            filteredItems.map((item) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => DoctorsScreen(
                        departmentId: item.id,
                      ), // ✅ نرسل ID
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.network(
                          item.imagePath,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Icon(
                            Icons.image_not_supported,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Color(0xFF11699C),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

      ],
    );

  }

}
