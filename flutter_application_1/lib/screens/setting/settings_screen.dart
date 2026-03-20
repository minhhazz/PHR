import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/emergency_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'edit_personal_info_screen.dart';
import 'edit_medical_info_screen.dart';

class SettingsScreen extends StatefulWidget {
  // Biến optional: Mở từ trang Hồ sơ thì có sẵn data, mở từ Home thì tự tải
  final int? userId;
  final Map<String, dynamic>? currentData;

  const SettingsScreen({super.key, this.userId, this.currentData});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Trạng thái của các nút Công tắc (Switch)
  bool _pushNotification = true;
  bool _medicationReminder = true;
  
  int _userId = 0;
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Nếu có truyền data từ trang trước thì dùng luôn, không thì gọi API tải mới
    if (widget.userId != null && widget.currentData != null) {
      _userId = widget.userId!;
      _userData = widget.currentData!;
      _isLoading = false;
    } else {
      _fetchData();
    }
  }

  // Tự động tải dữ liệu nếu mở thẳng từ màn hình Home
  Future<void> _fetchData() async {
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
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Cài đặt", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0066CC),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
        // 👉 Đảm bảo khi bấm quay lại, nó báo cho màn hình Hồ Sơ biết để tải lại cục Data mới
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true), 
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==========================================
                // 1. TÀI KHOẢN & BẢO MẬT
                // ==========================================
                const Text("Tài khoản & bảo mật", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                  child: Column(
                    children: [
                      _buildListTile(Icons.person_outline, "Thay đổi thông tin cá nhân", onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (context) => EditPersonalInfoScreen(userId: _userId, currentData: _userData)));
                        _fetchData(); // Tải lại data mới nhất sau khi sửa xong
                      }),
                      const Divider(height: 1, thickness: 1),
                      _buildListTile(Icons.medical_services_outlined, "Điều chỉnh thông tin y tế", onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (context) => EditMedicalInfoScreen(userId: _userId, currentData: _userData)));
                        _fetchData(); 
                      }),
                      const Divider(height: 1, thickness: 1),
                      
                      // 👉 NÚT ĐI TỚI MÀN HÌNH SOS KHẨN CẤP ĐƯỢC THÊM VÀO ĐÂY
                      _buildListTile(Icons.sos, "Thiết lập SOS Khẩn cấp", iconColor: Colors.red, onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencySettingsScreen()));
                        _fetchData(); // Tải lại data sau khi lưu xong SOS
                      }),
                      const Divider(height: 1, thickness: 1),

                      _buildSwitchTile(Icons.notifications, "Thông báo đẩy", _pushNotification, (val) => setState(() => _pushNotification = val)),
                      const Divider(height: 1, thickness: 1),
                      _buildSwitchTile(Icons.alarm_add, "Nhắc uống thuốc", _medicationReminder, (val) => setState(() => _medicationReminder = val)),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // ==========================================
                // 2. KẾT NỐI & DỮ LIỆU
                // ==========================================
                const Text("Kết nối & dữ liệu", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                  child: _buildListTile(Icons.cloud_outlined, "Đồng bộ dữ liệu", onTap: () {}),
                ),
                const SizedBox(height: 25),

                // ==========================================
                // 3. CHUNG
                // ==========================================
                const Text("Chung", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                  child: Column(
                    children: [
                      _buildListTile(Icons.language, "Ngôn ngữ", onTap: () {}),
                      const Divider(height: 1, thickness: 1),
                      _buildListTile(Icons.info_outline, "Hỗ trợ & điều khiển", onTap: () {}),
                      const Divider(height: 1, thickness: 1),
                      _buildListTile(Icons.dark_mode_outlined, "Chế độ tối", onTap: () {}),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
    );
  }

  // Widget hỗ trợ vẽ nút bấm mũi tên (Đã thêm biến iconColor để làm nút SOS màu đỏ)
  Widget _buildListTile(IconData icon, String title, {required VoidCallback onTap, Color? iconColor}) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? const Color(0xFF0066CC), size: 26),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: iconColor == Colors.red ? Colors.red : Colors.black87)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  // Widget hỗ trợ vẽ nút Công tắc (Switch)
  Widget _buildSwitchTile(IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF0066CC), size: 26),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Colors.blue,
      ),
    );
  }
}