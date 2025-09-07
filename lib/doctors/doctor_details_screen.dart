import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:g_project/doctors/doctor_model.dart';

class AppColors {
  static const primary = Color(0xFF11699C);
  static const accent = Color(0xFFFFC777);
  static const bg = Color(0xFFF7F8FA);
  static const textDark = Color(0xFF1F2937);
  static const textLight = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
}

Widget starRow(double rating, {double size = 20}) {
  final full = rating.floor();
  final hasHalf = (rating - full) >= 0.5;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      if (i < full) {
        return Icon(Icons.star, size: size, color: AppColors.accent);
      }
      if (i == full && hasHalf) {
        return Icon(Icons.star_half, size: size, color: AppColors.accent);
      }
      return Icon(Icons.star_border, size: size, color: AppColors.accent);
    }),
  );
}

class DoctorDetailsScreen extends StatefulWidget {
  final Doctor doctor;
  const DoctorDetailsScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  late Doctor currentDoctor;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    currentDoctor = widget.doctor;
    fetchDoctorDetails();
  }

  Future<void> fetchDoctorDetails() async {
    try {
      setState(() => isLoading = true);
      final _storage = StorageService();
      final token = await _storage.getToken();

      print("Token: $token");

      if (token == null || token.isEmpty) {
        print("Error: No token found or token is empty");
        throw Exception("لا يوجد توكن للمصادقة");
      }

      final response = await http.get(
        Uri.parse(
          'http://back.stoneempireegypt.com/api/doctors/${widget.doctor.id}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // تحويل available_appointments إلى ScheduleDay
        final List<dynamic> appointments = data["available_appointments"] ?? [];
        final List<ScheduleDay> schedule =
            appointments.map((appt) {
              final startTime = appt["start_time"]?.toString();
              final endTime = appt["end_time"]?.toString();

              // نحول is_booked لـ bool مهما كان نوعه
              final bool isBooked =
                  (appt["is_booked"] is bool)
                      ? appt["is_booked"]
                      : appt["is_booked"] == 1;

              return ScheduleDay(
                label: appt["day"] ?? "",
                hasSlots: !isBooked,
                slots:
                    (!isBooked &&
                            startTime != null &&
                            endTime != null &&
                            startTime.length >= 5 &&
                            endTime.length >= 5)
                        ? [
                          "${startTime.substring(0, 5)} - ${endTime.substring(0, 5)}",
                        ]
                        : [],
              );
            }).toList();

        setState(() {
          currentDoctor = Doctor(
            id: data["id"].toString(),
            name: data["name"] ?? currentDoctor.name,
            title: data["degree"] ?? currentDoctor.title,
            type: _mapDegreeToDoctorType(data["degree"] ?? ''),
            price:
                double.tryParse(data["price"].toString()) ??
                currentDoctor.price,
            avatarUrl: data["image_url"] ?? currentDoctor.avatarUrl,
            rating:
                double.tryParse(data["rate"].toString()) ??
                currentDoctor.rating,
            ratingCount: currentDoctor.ratingCount,
            waitTime: currentDoctor.waitTime,
            availabilityText: currentDoctor.availabilityText,
            schedule: schedule,
            reviews: currentDoctor.reviews,
            departmentId: data["department_id"] ?? currentDoctor.departmentId,
            description: data["description"],
            phone: data["phone"],
          );
        });
        print("Doctor details loaded: ${currentDoctor.name}");
      } else {
        print("Failed to load doctor details: ${response.statusCode}");
        setState(() {
          errorMessage = "فشل تحميل بيانات الطبيب: ${response.statusCode}";
        });
      }
    } catch (e,st) {
      print("Error fetching doctor details: $st");
      setState(() {
        errorMessage = "حدث خطأ أثناء تحميل البيانات: $e";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  DoctorType _mapDegreeToDoctorType(String degree) {
    switch (degree) {
      case "اخصائي":
        return DoctorType.specialist;
      case "استشاري":
        return DoctorType.consultant;
      case "استاذ دكتور":
        return DoctorType.professor;
      case "استشارة الكترونية":
        return DoctorType.eConsult;
      default:
        return DoctorType.all;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: const Text("بيانات الدكتور"),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.cancel_sharp, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body:
            isLoading
                ? Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(
                  child: Text(
                    errorMessage!,
                    style: TextStyle(color: Colors.red),
                  ),
                )
                : _DoctorContent(doctor: currentDoctor),
      ),
    );
  }
}

class _DoctorContent extends StatelessWidget {
  final Doctor doctor;
  const _DoctorContent({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Header(doctor: doctor)),
        SliverToBoxAdapter(child: _InfoStrip(doctor: doctor)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _ScheduleSection(days: doctor.schedule),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverToBoxAdapter(child: _ReviewsSection(doctor: doctor)),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final Doctor doctor;
  const _Header({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Row(children: [starRow(doctor.rating, size: 20)]),
                const SizedBox(height: 10),
                Text(
                  doctor.description?.isNotEmpty == true
                      ? doctor.description!
                      : doctor.title,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      builder:
                          (_) => Padding(
                            padding: const EdgeInsets.all(16),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.border,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const Text(
                                    "نبذة عن الطبيب",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    doctor.description?.isNotEmpty == true
                                        ? doctor.description!
                                        : doctor.title,
                                    style: const TextStyle(
                                      color: AppColors.textDark,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    );
                  },
                  child: const Text(
                    "المزيد",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 96,
              height: 96,
              color: AppColors.bg,
              child: Image.network(
                doctor.avatarUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => const Icon(Icons.person, size: 48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoStrip extends StatelessWidget {
  final Doctor doctor;
  const _InfoStrip({required this.doctor});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            bottom: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: AppColors.textLight),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        tile(
          Icons.account_balance_wallet,
          "سعر الكشف",
          "${doctor.price.toInt()} ج.م",
        ),
        tile(
          Icons.access_time,
          "وقت الانتظار",
          doctor.waitTime.isEmpty ? "غير محدد" : doctor.waitTime,
        ),
        tile(
          Icons.phone,
          "رقم الهاتف",
          doctor.phone?.isNotEmpty == true ? doctor.phone! : "غير متاح",
        ),
      ],
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  final List<ScheduleDay> days;
  const _ScheduleSection({required this.days});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "اختر ميعاد حجزك",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        days.isEmpty
            ? const Text(
              "لا توجد مواعيد متاحة",
              style: TextStyle(color: AppColors.textLight),
            )
            : Row(
              children:
                  days.map((d) => Expanded(child: _DayCard(day: d))).toList(),
            ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final ScheduleDay day;
  const _DayCard({required this.day});

  @override
  Widget build(BuildContext context) {
    final hasSlots = day.hasSlots && day.slots.isNotEmpty;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Center(
              child: Text(
                day.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (hasSlots) ...[
            for (final s in day.slots) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  s,
                  style: const TextStyle(color: AppColors.textDark),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text("حجز موعد في $s")));
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "احجز",
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
          ] else ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "لا توجد مواعيد متاحة",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textLight),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text("احجز"),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  final Doctor doctor;
  const _ReviewsSection({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          "تقييمات الزائرين",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        doctor.reviews.isEmpty
            ? const Text(
              "لا توجد تقييمات متاحة",
              style: TextStyle(color: AppColors.textLight),
            )
            : Column(
              children:
                  doctor.reviews
                      .take(3)
                      .map((r) => _ReviewCard(review: r))
                      .toList(),
            ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () {},
            child: const Text(
              "عرض المزيد",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final date =
        "${review.date.year}-${review.date.month.toString().padLeft(2, '0')}-${review.date.day.toString().padLeft(2, '0')}";
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              starRow(review.rating, size: 18),
              const Spacer(),
              Text(date, style: const TextStyle(color: AppColors.textLight)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.text,
            style: const TextStyle(color: AppColors.textDark, height: 1.5),
          ),
          const SizedBox(height: 6),
          Text(
            review.author,
            style: const TextStyle(
              color: AppColors.textLight,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
