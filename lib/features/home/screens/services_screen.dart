import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

class ServiceItem {
  final String imagePath;
  final String title;
  final String description;

  ServiceItem({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  TextEditingController searchController = TextEditingController();
  List<ServiceItem> allItems = [];
  List<ServiceItem> filteredItems = [];
  File? _profileImage;


  @override
  void initState() {
    super.initState();
    loadProfileImage();

    allItems = [
      ServiceItem(
        imagePath: AppImages.obstetricsGynecology,
        title: 'النساء والتوليد',
        description:
        'تقديم خدمات متكاملة للنساء الحوامل تشمل المتابعة خلال فترة الحمل وخدمات الولادة الطبيعية أو القيصرية، مع رعاية خاصة للأم والطفل بعد الولادة',
      ),
      ServiceItem(
        imagePath: AppImages.cosmeticConsultation,
        title: 'الاستشارات التجميلية',
        description:
        'تقديم استشارات في مجال التجميل، تشمل جراحة الأنف، تجميل الوجه، وخدمات غير جراحية لتحسين المظهر',
      ),
      ServiceItem(
        imagePath: AppImages.medicalConsultation,
        title: 'الاستشارات الطبية',
        description:
        'توفير استشارات متخصصة مع أطباء في مجالات متعددة مثل الطب العام، الجراحة، أمراض القلب، والأورام، حيث يتم تقييم الحالة الصحية وتقديم التوصيات العلاجية المناسبة',
      ),
      ServiceItem(
        imagePath: AppImages.treatmentAccommodation,
        title: 'العلاج والإقامة',
        description:
        'تقديم خدمات العلاج والإقامة للمرضى في غرف مجهزة بأنواع مختلفة، مع توفير رعاية تمريضية على مدار الساعة لتلبية احتياجات المرضى',
      ),
      ServiceItem(
        imagePath: AppImages.surgeries,
        title: 'العمليات الجراحية',
        description:
        'إجراء عمليات جراحية شاملة تشمل الجراحة العامة، الجراحة التجميلية، جراحة القلب، وغيرها من التخصصات، مع فريق طبي متخصص ومعدات حديثة',
      ),
      ServiceItem(
        imagePath: AppImages.chemotherapy,
        title: 'العلاج الكيميائي',
        description:
        'تقديم العلاج الكيميائي للمرضى الذين يعانون من الأورام، مع متابعة دقيقة لحالتهم الصحية وتقديم الدعم النفسي والعلاج التمريضي',
      ),
      ServiceItem(
        imagePath: AppImages.radiologyLab,
        title: 'الأشعة والتحاليل',
        description:
        'إجراء فحوصات أشعة متنوعة مثل الأشعة السينية، الرنين المغناطيسي، والأشعة المقطعية، بالإضافة إلى الفحوصات المخبرية مثل تحاليل الدم والبول لتشخيص الأمراض',
      ),
      ServiceItem(
        imagePath: AppImages.physiotherapyRehab,
        title: 'العلاج الطبيعي وإعادة التأهيل',
        description:
        'برامج تأهيل متخصصة للمصابين بعد الحوادث أو العمليات الجراحية، تتضمن جلسات علاج طبيعي لتحسين الحركة واستعادة الوظائف',
      ),
      ServiceItem(
        imagePath: AppImages.intensiveCare,
        title: 'الرعاية المركزة (ICU)',
        description:
        'وحدات متخصصة للعناية المركزة للمرضى في حالات حرجة، تشمل العناية المركزة للكبار والأطفال حديثي الولادة',
      ),
      ServiceItem(
        imagePath: AppImages.psychiatryBehavioral,
        title: 'الطب النفسي والعلاج السلوكي',
        description:
        'تقديم خدمات الاستشارات النفسية والعلاج السلوكي لمساعدة المرضى في التعامل مع الاضطرابات النفسية وتحسين جودة حياتهم',
      ),
      ServiceItem(
        imagePath: AppImages.vaccinations,
        title: 'التطعيمات',
        description:
        'تقديم خدمات التطعيمات للأطفال والبالغين لحماية المجتمع من الأمراض المعدية، مع متابعة تواريخ الجرعات اللازمة',
      ),
      ServiceItem(
        imagePath: AppImages.endoscopy,
        title: 'المناظير',
        description:
        'إجراء فحوصات بالمنظار لتشخيص وعلاج العديد من الحالات الطبية، مثل فحص الجهاز الهضمي أو التنفسي',
      ),
      ServiceItem(
        imagePath: AppImages.incubators,
        title: 'الحضانات',
        description:
        'توفير رعاية خاصة للأطفال حديثي الولادة الذين يحتاجون إلى مراقبة دقيقة ودعم طبي في وحدات الحضانة',
      ),
      ServiceItem(
        imagePath: AppImages.emergency,
        title: 'الطوارئ',
        description:
        'تقديم رعاية فورية للحالات الطارئة من خلال وحدة الطوارئ، مع فرق طبية مدربة للتعامل مع الإصابات الحادة والحالات الحرجة',
      ),
    ];

    filteredItems = allItems;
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: ListView(
        padding: EdgeInsets.only(top: 20.h, bottom: 20.h),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 30.w,
              vertical: 20,
            ),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: const Color(
                      0xFF11699C,
                    ).withOpacity(0.7), // ظل أزرق خفيف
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
                  suffixIcon: Icon(
                    Icons.search,
                    color: Color(0xFF11699C),
                  ),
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
                    filteredItems =
                        allItems
                            .where(
                              (item) =>
                              item.title.contains(value),
                        )
                            .toList();
                  });
                },
              ),
            ),
          ),
          SizedBox(height: 30.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Wrap(
              spacing: 40,
              runSpacing: 40,
              alignment: WrapAlignment.center,
              children:
              filteredItems.map((item) {
                return Center(
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      ClipOval(
                        child: Image.asset(
                          item.imagePath,
                          width: 220.w,
                          height: 220.h,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: 300.w,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(
                            0xFF11699C,
                          ).withOpacity(
                            0.4,
                          ), // لون خلفية شفاف بسيط
                          border: Border.all(
                            color: Colors.white, // لون الإطار
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(
                            20,
                          ),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.center,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F5B85),
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                item.description,
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xf7ffffff),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
