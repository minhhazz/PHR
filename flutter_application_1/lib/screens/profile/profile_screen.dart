import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; 
import 'package:flutter_application_1/login/login_screen.dart'; 
import '../setting/settings_screen.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Biến trạng thái
  Map<String, dynamic> _userData = {}; 
  bool _isLoading = true;
  int _userId = 0;
  String _emergencyName = "Chưa cập nhật";
  String _emergencyPhone = "Chưa cập nhật";
  String _emergencyRelation = "";

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  // Lấy dữ liệu hồ sơ từ API
  Future<void> _fetchUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('userId') ?? 0;

    if (_userId == 0) return;

    final url = Uri.parse('https://10.0.2.2:7299/api/Users/$_userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _userData = jsonDecode(response.body);
          _isLoading = false;
          _emergencyName = _userData['emergencyName'] ?? "Chưa cập nhật";
          _emergencyPhone = _userData['emergencyPhone'] ?? "Chưa cập nhật";
          _emergencyRelation = _userData['emergencyRelation'] ?? "";
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải thông tin: $e");
      setState(() => _isLoading = false);
    }
  }

  // Xử lý Đăng xuất
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
    
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()), 
      (route) => false,
    );
  }

  // Format ngày sinh (DD/MM/YYYY)
  String _formatDate(String? dateStr) {
    if (dateStr == null) return "Chưa cập nhật";
    return DateFormat('dd/MM/yyyy').format(DateTime.parse(dateStr));
  }
  
  // Ánh xạ giới tính từ số sang chữ
  String _formatGender(int? genderByte) {
    if (genderByte == 0) return "Nữ";
    if (genderByte == 1) return "Nam";
    if (genderByte == 2) return "Khác";
    return "Chưa cập nhật";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      
      // Thanh AppBar & Nút Cài đặt
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: const Text("HỒ SƠ CÁ NHÂN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen(userId: _userId, currentData: _userData)),
              );
              // Tải lại trang nếu có thay đổi thông tin
              if (result == true) {
                setState(() => _isLoading = true);
                _fetchUserProfile();
              }
            },
          )
        ],
      ),
      
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // Khối Header (Avatar, Tên, SĐT)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 30, top: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFF0066CC),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white24,
                        backgroundImage: AssetImage("assets/images/avatar.png"),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _userData['full_name'] ?? "Chưa có tên",
                      style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _userData['phone_number'] ?? "Chưa có SĐT",
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),

              // Khối danh sách thông tin
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildInfoCard(Icons.cake, "Ngày sinh", _formatDate(_userData['dob'])),
                    const SizedBox(height: 12),
                    _buildInfoCard(Icons.person, "Giới tính", _formatGender(_userData['gender'])),
                    const SizedBox(height: 12),
                    _buildInfoCard(Icons.water_drop, "Nhóm máu", _userData['blood_type'] ?? "Chưa cập nhật"),
                    const SizedBox(height: 12),
                    _buildInfoCard(Icons.medical_information, "Tình trạng dị ứng", _userData['allergies'] ?? "Không"),
                    const SizedBox(height: 12),
                    _buildInfoCard(Icons.badge, "CCCD", _userData['cccd'] ?? "Chưa cập nhật"),
                    
                    const SizedBox(height: 25),

                    const Divider(thickness: 2),
                    const SizedBox(height: 10),
                    const Text(
                      "THÔNG TIN LIÊN HỆ KHẨN CẤP (SOS)", 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    
                    _buildInfoCard(
                      Icons.contact_emergency, 
                      "Người liên hệ", 
                      _emergencyRelation.isNotEmpty ? "$_emergencyName ($_emergencyRelation)" : _emergencyName,
                      iconColor: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    
                    _buildInfoCard(
                      Icons.phone_in_talk, 
                      "SĐT Khẩn cấp", 
                      _emergencyPhone,
                      iconColor: Colors.red,
                      valueColor: Colors.red, 
                    ),
                

                    const SizedBox(height: 30),
                    
                    // Nút Đăng xuất
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout, color: Colors.white),
                        label: const Text("ĐĂNG XUẤT", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              )
            ],
          ),
    );
  }

  // Khung vẽ từng dòng thông tin (👉 Đã thêm biến iconColor và valueColor để đổi màu tùy ý)
  Widget _buildInfoCard(IconData icon, String title, String value, {Color? iconColor, Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? const Color(0xFF0066CC), size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  value, 
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.w600, 
                    color: valueColor ?? Colors.black87
                  )
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}