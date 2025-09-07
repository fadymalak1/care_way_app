import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/screens/login_screen.dart';
import 'package:g_project/features/auth/screens/register_screen.dart';
import 'package:g_project/features/auth/screens/welcome_screen.dart';
import 'package:g_project/features/home/layout.dart';
import 'notification/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 تهيئة SharedPreferences
  final _storage = const FlutterSecureStorage();
  final token = await _storage.read(key: "auth_token");

  // 🔹 تهيئة الإشعارات
  await NotificationService().init();

  runApp(
    ProviderScope( // مهم لـ Riverpod
      child: MyApp(isLoggedIn: token != null),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          theme: ThemeData(
            primaryColor:  Color(0xFF11699C),
            scaffoldBackgroundColor: Colors.white,

          ),
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: isLoggedIn ? HomeLayout() : const WelcomeScreen(),
        );
      },
    );
  }
}

