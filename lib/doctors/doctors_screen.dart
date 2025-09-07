import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:g_project/doctors/doctor_model.dart';
import 'package:g_project/doctors/doctor_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة import لـ SharedPreferences

class DoctorsScreen extends StatefulWidget {
  final int departmentId; // رقم العيادة (القسم)

  const DoctorsScreen({super.key, required this.departmentId});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  DoctorType selectedFilter = DoctorType.all;
  TextEditingController searchController = TextEditingController();

  List<Doctor> doctors = [];
  bool isLoading = true;

  String normalizeArabic(String text) {
    return text
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  List<Doctor> get filteredDoctors {
    String query = normalizeArabic(searchController.text.toLowerCase());
    return doctors.where((doc) {
      bool matchesType =
          selectedFilter == DoctorType.all || doc.type == selectedFilter;
      bool matchesSearch =
          query.isEmpty ||
          normalizeArabic(doc.name.toLowerCase()).contains(query) ||
          normalizeArabic(doc.title.toLowerCase()).contains(query);
      return matchesType && matchesSearch;
    }).toList();
  }

  Future<void> fetchDoctorsFromApi() async {
    try {
      setState(() => isLoading = true);
      final _storage = StorageService();
      final token = await _storage.getToken();

      print("Token: $token"); // طباعة الـ token للتحقق

      if (token == null || token.isEmpty) {
        print("Error: No token found or token is empty");
        throw Exception("لا يوجد توكن للمصادقة");
      }

      final response = await http.get(
        Uri.parse(
          'http://back.stoneempireegypt.com/api/departments/${widget.departmentId}',
        ),
        headers: {
          'Authorization': 'Bearer $token', // إضافة الـ token في رأس الطلب
          'Accept': 'application/json', // لضمان قبول استجابة JSON
        },
      );

      print("Response status: ${response.statusCode}"); // طباعة حالة الاستجابة
      print("Response body: ${response.body}"); // طباعة جسم الاستجابة

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> doctorsJson = data["doctors"];
        print("Fetched doctors: $doctorsJson"); // طباعة بيانات الأطباء

        setState(() {
          doctors =
              doctorsJson.map((jsonDoc) {
                DoctorType docType;
                switch (jsonDoc["degree"]) {
                  case "اخصائي":
                    docType = DoctorType.specialist;
                    break;
                  case "استشاري":
                    docType = DoctorType.consultant;
                    break;
                  case "استاذ دكتور":
                    docType = DoctorType.professor;
                    break;
                  default:
                    docType = DoctorType.all;
                }

                return Doctor(
                  id: jsonDoc["id"].toString(),
                  name: jsonDoc["name"] ?? "",
                  title: jsonDoc["degree"] ?? "",
                  type: docType,
                  price: double.tryParse(jsonDoc["price"].toString()) ?? 0,
                  avatarUrl: jsonDoc["image_url"] ?? "",
                  rating: double.tryParse(jsonDoc["rate"].toString()) ?? 0,
                  ratingCount: 0,
                  waitTime: '',
                  availabilityText: '',
                  schedule: [],
                  reviews: [],
                  departmentId: widget.departmentId.toString(),
                );
              }).toList();
        });
        print("Doctors loaded: ${doctors.length}");
      } else {
        print("Failed to load doctors: ${response.statusCode}");
        throw Exception("فشل تحميل البيانات: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching doctors: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void navigateToDoctorDetails(Doctor doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorDetailsScreen(doctor: doctor),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchDoctorsFromApi();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          elevation: 0.8,
          backgroundColor: AppColors.primary,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text(
            'الأطباء',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.cancel_sharp, color: Colors.white, size: 30),
            ),
          ],
        ),
        body:
            isLoading
                ? Center(child: CircularProgressIndicator())
                : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 15),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 20,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textDark.withOpacity(0.7),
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
                                hintText: "ابحث هنا....",
                                hintStyle: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                  color: AppColors.textLight,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30.r),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon:
                                    searchController.text.isEmpty
                                        ? null
                                        : IconButton(
                                          icon: Icon(
                                            Icons.cancel_sharp,
                                            color: AppColors.primary,
                                          ),
                                          onPressed: () {
                                            searchController.clear();
                                            setState(() {});
                                          },
                                        ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppColors.primary,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 30),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _filterButton('الكل', DoctorType.all),
                              SizedBox(width: 8),
                              _filterButton('أخصائي', DoctorType.specialist),
                              SizedBox(width: 8),
                              _filterButton('استشاري', DoctorType.consultant),
                              SizedBox(width: 8),
                              _filterButton(
                                'أستاذ جامعي',
                                DoctorType.professor,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: fetchDoctorsFromApi,
                            child:
                                filteredDoctors.isEmpty
                                    ? Center(
                                      child: Text(
                                        "لا يوجد أطباء متاحين أو فشل تحميل البيانات",
                                      ),
                                    )
                                    : ListView.builder(
                                      itemCount: filteredDoctors.length,
                                      itemBuilder: (context, index) {
                                        return _doctorCard(
                                          filteredDoctors[index],
                                        );
                                      },
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _filterButton(String label, DoctorType type) {
    final bool isSelected = selectedFilter == type;
    return InkWell(
      onTap: () {
        setState(() => selectedFilter = type);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.accent : AppColors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _doctorCard(Doctor doc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Card(
          color: Colors.white,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.name,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            doc.title,
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 8),
                          starRow(doc.rating, size: 18),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.attach_money,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'الكشف: ${doc.price.toInt()} جنيه',
                                style: TextStyle(color: AppColors.textDark),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 32,
                      foregroundImage: NetworkImage(doc.avatarUrl),
                      backgroundColor: AppColors.border,
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          doc.availabilityText.isEmpty
                              ? "موعد الحجز سيحدد لاحقاً"
                              : doc.availabilityText,
                          style: TextStyle(color: AppColors.textLight),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => navigateToDoctorDetails(doc),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'احجز الآن',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// افتراضيًا، أضفت دالة starRow إذا كانت غير موجودة (بناءً على الكود الأصلي)
Widget starRow(double rating, {double size = 18}) {
  // هنا يمكنك تنفيذ عرض النجوم بناءً على التقييم
  // مثال بسيط:
  return Row(
    children: List.generate(5, (index) {
      return Icon(
        index < rating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: size,
      );
    }),
  );
}
