import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';
import 'package:g_project/features/auth/screens/forget_password_screen.dart';
import 'package:g_project/features/auth/screens/register_screen.dart';
import 'package:g_project/features/home/layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final formfield = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool passToggle = true;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    loadSavedLogin();
  }

  Future<void> loadSavedLogin() async {
    final repo = ref.read(authRepositoryProvider);
    final savedUserJson = await repo.getUserJson();
    final token = await repo.getToken();

    if (savedUserJson != null && token != null) {
      final user = jsonDecode(savedUserJson);
      setState(() {
        emailController.text = user["email"] ?? "";
        rememberMe = true;
      });

      // تسجيل دخول تلقائي
      await loginUser();
    }
  }

  Future<void> loginUser() async {
    final notifier = ref.read(authStateProvider.notifier);

    await notifier.login(
      emailController.text.trim(),
      passController.text.trim(),
    );

    final state = ref.read(authStateProvider);

    state.when(
      data: (res) {
        if (res != null && res.success) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeLayout()),
            (route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res?.message ?? "فشل تسجيل الدخول"),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      loading: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("جاري تسجيل الدخول...")),
        );
      },
      error: (e, st) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("خطأ في الاتصال بالسيرفر"),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFD4E6FF),
      body: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            child: Image.asset(AppImages.login, fit: BoxFit.cover),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.55,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formfield,
                  child: Column(
                    children: [
                      const SizedBox(height: 35),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(
                          color: const Color(0xFF1F2D3D),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "البريد الإلكتروني مطلوب";
                          }
                          if (!value.contains('@')) return "أدخل بريد إلكتروني صحيح";
                          return null;
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 16.w,
                          ),
                          hintText: "البريد الإلكتروني",
                          hintStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: const Color(0x7A050D26),
                          ),
                          prefixIcon: const Icon(
                            Icons.email,
                            color: Color(0xC811699C),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xC811699C),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      TextFormField(
                        controller: passController,
                        obscureText: passToggle,
                        style: TextStyle(
                          color: const Color(0xFF1F2D3D),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "كلمة المرور مطلوبة";
                          }
                          if (value.length < 8) {
                            return "كلمة المرور يجب أن تكون 8 أحرف على الأقل";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 16.w,
                          ),
                          hintText: "كلمة المرور",
                          hintStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: const Color(0x7A050D26),
                          ),
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Color(0xC811699C),
                          ),
                          suffixIcon: InkWell(
                            onTap: () => setState(() => passToggle = !passToggle),
                            child: Icon(
                              passToggle
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0x943C5A6E),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xC811699C),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Checkbox(
                            value: rememberMe,
                            activeColor: const Color(0xFF11699C),
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                          ),
                          const Text(
                            "تذكرني",
                            style: TextStyle(
                              color: Color(0xFF11699C),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ForgetPasswordScreen()),
                              );
                            },
                            child: const Text(
                              "نسيت كلمة المرور؟",
                              style: TextStyle(color: Color(0xA111699C)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      isLoading
                          ? const CircularProgressIndicator(color: Color(0xFF11699C))
                          : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF11699C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 50,
                            vertical: 14,
                          ),
                        ),
                        onPressed: () {
                          if (formfield.currentState!.validate()) {
                            loginUser();
                          }
                        },
                        child: Text(
                          "تسجيل الدخول",
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "ليس لديك حساب؟ ",
                            style: TextStyle(color: Color(0xA111699C)),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const RegisterScreen()),
                              );
                            },
                            child: const Text(
                              "إنشاء حساب",
                              style: TextStyle(
                                color: Color(0xFFF3B23E),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
