import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/laboratory/dataoldlab.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  File? _profileImage;


  @override
  void initState() {
    super.initState();
    loadProfileImage();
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
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: Colors.white,
            extendBody: true,
            body: Stack(
              children: [

                Column(
                  children: [
                    SizedBox(height: 120.h),
                    Center(
                      child: Image.asset(
                        AppImages.lab,
                        width: 100,
                        height: 100,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Center(
                      child: Text(
                        'المعمل',
                        style: TextStyle(
                          fontSize: 27.sp,
                          color: Color(0xFF11699C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20.r),
                          color: Color(0xFF11699C),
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
                        ),

                        height: 50.h,
                        width: 300.h,
                        child: TextButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => PreviousLabResultsScreen(),
                              ),
                            );
                          },
                          label: Text(
                            "الأطلاع على النتائج",
                            style: TextStyle(
                              color: Color(0xF7FFFFFF),
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          icon: Icon(
                            Icons.receipt,
                            color: Color(0xF7FFFFFF),
                            size: 25,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),


              ],
            ),
          ),
        );
      },
    );
  }
}
