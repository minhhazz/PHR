import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'login/login_screen.dart'; 
import 'screens/reminder/notification_service.dart';
//import 'screens/profile_setup_screen.dart';

// 👉 LƯU Ý Ở ĐÂY 1: Tạo chìa khóa vạn năng toàn cục
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

// 👉 1. Thêm 'async' vào hàm main
void main() async {
  // 👉 2. Bắt buộc có dòng này khi hàm main là async
  WidgetsFlutterBinding.ensureInitialized(); 
  HttpOverrides.global = MyHttpOverrides(); 
  
  // 👉 3. Khởi tạo dịch vụ thông báo
  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, 
      title: 'PHR Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF1E88E5),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        textTheme: GoogleFonts.robotoTextTheme(
          Theme.of(context).textTheme,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(), 

    );
  }
}