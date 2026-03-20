import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencySettingsScreen extends StatefulWidget {
  const EmergencySettingsScreen({super.key});

  @override
  State<EmergencySettingsScreen> createState() => _EmergencySettingsScreenState();
}

class _EmergencySettingsScreenState extends State<EmergencySettingsScreen> {
  final TextEditingController _cccdController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  
  // 👉 1. Thêm biến cho Dropdown Menu chọn Quan hệ
  final List<String> _relationOptions = ['Bố', 'Mẹ', 'Vợ', 'Chồng', 'Anh', 'Chị', 'Em', 'Con', 'Khác'];
  String? _selectedRelation;
  final TextEditingController _customRelationController = TextEditingController();
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentData(); // Gọi hàm lấy dữ liệu khi vừa mở màn hình
  }

  // Lấy dữ liệu cũ từ Database hiện lên các ô nhập
  Future<void> _loadCurrentData() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    
    // Nếu chưa đăng nhập thì tắt vòng quay luôn
    if (userId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    // 👉 Đã sửa lại URL cho khớp chính xác với [HttpGet("{userId}")] trong C#
    final url = Uri.parse('https://10.0.2.2:7299/api/Users/$userId'); 
    
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _cccdController.text = data['cccd']?.toString() ?? '';
          _nameController.text = data['emergencyName']?.toString() ?? '';
          _phoneController.text = data['emergencyPhone']?.toString() ?? '';
          
          // 👉 Logic đổ dữ liệu cũ vào Dropdown Quan hệ
          String dbRelation = data['emergencyRelation']?.toString() ?? "";
          if (_relationOptions.contains(dbRelation)) {
            _selectedRelation = dbRelation;
          } else if (dbRelation.isNotEmpty) {
            _selectedRelation = 'Khác';
            _customRelationController.text = dbRelation;
          }
        });
      } else {
        debugPrint("Lỗi API, Server trả về mã: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Lỗi kết nối hoặc parse dữ liệu: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Hàm lưu dữ liệu khi bấm nút Cập nhật
  Future<void> _saveEmergencyInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    if (userId == null) return;

    // Chốt lại giá trị Quan hệ cần gửi lên server
    String finalRelation = (_selectedRelation == 'Khác') 
        ? _customRelationController.text.trim() 
        : (_selectedRelation ?? "");

    final url = Uri.parse('https://10.0.2.2:7299/api/Users/update-emergency/$userId');
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "Cccd": _cccdController.text.trim(),
          "EmergencyName": _nameController.text.trim(),
          "EmergencyPhone": _phoneController.text.trim(),
          "EmergencyRelation": finalRelation, // Gửi dữ liệu từ Menu thả xuống
        }),
      );

      if (!mounted) return;
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.green));
        Navigator.pop(context); // Lưu xong thì tự động đóng màn hình
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi khi cập nhật!'), backgroundColor: Colors.red));
      }
    } catch (e) {
      debugPrint("Lỗi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("HỒ SƠ KHẨN CẤP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.medical_information, size: 80, color: Colors.red),
                const SizedBox(height: 10),
                const Text("Thông tin này sẽ giúp y bác sĩ tra cứu và liên hệ với người nhà của bạn trong trường hợp khẩn cấp.", textAlign: TextAlign.center),
                const SizedBox(height: 25),
                
                TextField(controller: _cccdController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Số CCCD của bạn (Dùng để tra cứu)", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Tên người liên hệ khẩn cấp", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "Số điện thoại người liên hệ", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                
                // 👉 2. Menu thả xuống chọn quan hệ
                DropdownButtonFormField<String>(
                  value: _selectedRelation,
                  decoration: const InputDecoration(
                    labelText: "Mối quan hệ",
                    border: OutlineInputBorder(),
                  ),
                  items: _relationOptions.map((String val) {
                    return DropdownMenuItem(value: val, child: Text(val));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedRelation = val;
                    });
                  },
                ),
                const SizedBox(height: 15),

                // 👉 3. Ô nhập tay (Chỉ hiện ra nếu chọn "Khác")
                if (_selectedRelation == 'Khác') ...[
                  TextField(
                    controller: _customRelationController,
                    decoration: const InputDecoration(
                      labelText: "Nhập mối quan hệ khác",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
                
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: _saveEmergencyInfo,
                    child: const Text("CẬP NHẬT THÔNG TIN", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),
    );
  }
}