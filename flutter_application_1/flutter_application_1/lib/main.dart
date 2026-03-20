import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart'; // Chúng ta sẽ tạo file này ở bước 3

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PHR Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Cấu hình màu chủ đạo là Xanh Y Tế
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF1E88E5),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA), // Màu nền xám nhẹ
        // Dùng Google Fonts cho toàn bộ app
        textTheme: GoogleFonts.robotoTextTheme(
          Theme.of(context).textTheme,
        ),
        useMaterial3: true,
      ),
      // Màn hình đầu tiên hiện ra là HomeScreen
      home: const HomeScreen(),
    );
  }
}