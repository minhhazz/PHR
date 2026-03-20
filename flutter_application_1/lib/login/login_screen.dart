import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Thư viện gọi mạng
import 'dart:convert'; // Thư viện xử lý JSON
import '../screens/home_screen.dart';
import 'register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Hàm gọi API Đăng nhập
  Future<void> _login() async {
    String phone = _phoneController.text;
    String password = _passwordController.text;

    // Dùng IP 10.0.2.2 để máy ảo Android kết nối ra localhost của máy tính
    final url = Uri.parse('https://10.0.2.2:7299/api/Auth/login');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phoneNumber": phone,
          "password": password
        }),
      );

      // Nếu API trả về 200 (Thành công)
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // --- BẮT ĐẦU PHẦN LƯU DỮ LIỆU ---
        final prefs = await SharedPreferences.getInstance();
        if (data['userId'] != null) {
          await prefs.setInt('userId', data['userId']); 
        }
        await prefs.setString('fullName', data['fullName']);
        // --- KẾT THÚC PHẦN LƯU DỮ LIỆU ---
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Chào mừng ${data['fullName']}!"), backgroundColor: Colors.green),
        );
        Future.delayed(const Duration(seconds: 1), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen(fullName: data['fullName'])),
          );
        });
      } else {
        // NẾU LỖI THÌ CHỈ HIỆN THÔNG BÁO ĐỎ
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sai số điện thoại hoặc mật khẩu!"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint("Lỗi kết nối: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi mạng, không thể kết nối tới Server!"), backgroundColor: Colors.orange),
      );
    }
  }

  // =========================================================
  // 👉 BẮT ĐẦU PHẦN LOGIC TÍNH NĂNG SOS KHẨN CẤP
  // =========================================================
  void _showEmergencyDialog(BuildContext context) {
    final TextEditingController cccdCheckController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text("TRA CỨU SOS", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Nhập số CCCD của người bị nạn để tìm số điện thoại người nhà."),
            const SizedBox(height: 15),
            TextField(
              controller: cccdCheckController,
              decoration: const InputDecoration(labelText: "Số Căn cước công dân", border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final cccd = cccdCheckController.text.trim();
              if (cccd.isEmpty) return;

              final url = Uri.parse('https://10.0.2.2:7299/api/Users/emergency/$cccd');
              try {
                final response = await http.get(url);
                if (!context.mounted) return;
                
                if (response.statusCode == 200) {
                  final data = jsonDecode(response.body);
                  Navigator.pop(context); // Đóng pop-up nhập
                  _showResultDialog(context, data); // Mở pop-up kết quả
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Không tìm thấy dữ liệu cho CCCD này!"), backgroundColor: Colors.red));
                }
              } catch (e) {
                debugPrint("Lỗi tra cứu: $e");
              }
            },
            child: const Text("Tìm kiếm", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showResultDialog(BuildContext context, dynamic data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Center(child: Text("THÔNG TIN NGƯỜI THÂN", style: TextStyle(fontWeight: FontWeight.bold))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Người gặp nạn: ${data['fullName'] ?? 'Không rõ'}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(thickness: 2),
            const SizedBox(height: 10),
            Text("Liên hệ: ${data['emergencyName'] ?? 'Chưa cập nhật'}", style: const TextStyle(fontSize: 16)),
            Text("Quan hệ: ${data['emergencyRelation'] ?? 'Chưa cập nhật'}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.phone, color: Colors.red, size: 30),
                  const SizedBox(width: 15),
                  Expanded(child: Text("${data['emergencyPhone'] ?? '---'}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red))),
                ],
              ),
            )
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng", style: TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
  // =========================================================
  // 👉 KẾT THÚC PHẦN LOGIC TÍNH NĂNG SOS KHẨN CẤP
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.local_hospital, size: 100, color: Colors.blueAccent),
                const SizedBox(height: 20),
                const Text(
                  'PHR DEMO',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Số điện thoại',
                    prefixIcon: const Icon(Icons.phone),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('ĐĂNG NHẬP', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    'Đăng ký Tài Khoản',
                    style: TextStyle(color: Colors.blueAccent, fontSize: 16),
                  ),
                ),
                
                // 👉 ĐÂY LÀ NÚT BẤM SOS VỪA ĐƯỢC THÊM VÀO
                const SizedBox(height: 10),
                const Divider(), // Đường kẻ ngang cho đẹp
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _showEmergencyDialog(context),
                  icon: const Icon(Icons.sos, color: Colors.red, size: 28),
                  label: const Text("TRA CỨU KHẨN CẤP (SOS)", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}