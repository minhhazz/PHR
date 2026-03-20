import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cccdController = TextEditingController();
  int? _selectedGender; 
  DateTime? _selectedDate; // Lưu ngày sinh
  
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _register() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();
    String cccd = _cccdController.text.trim();

    // Kiểm tra trống
    if (name.isEmpty || phone.isEmpty || password.isEmpty || cccd.isEmpty || _selectedGender == null || _selectedDate == null) {
      _showSnackBar("Vui lòng nhập đầy đủ thông tin!", Colors.orange);
      return;
    }

    // Quy tắc SĐT (10 số) và CCCD (12 số)
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      _showSnackBar("Số điện thoại phải đủ 10 chữ số!", Colors.red);
      return;
    }
    if (!RegExp(r'^[0-9]{12}$').hasMatch(cccd)) {
      _showSnackBar("Số CCCD phải đủ 12 chữ số!", Colors.red);
      return;
    }

    final url = Uri.parse('https://10.0.2.2:7299/api/Auth/register');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fullName": name,
          "phoneNumber": phone,
          "password": password,
          "cccd": cccd,
          "gender": _selectedGender,
          "dob": _selectedDate!.toIso8601String(), // Gửi định dạng ngày chuẩn
        }),
      );

      if (!mounted) return;
      
      // 👉 NẾU MÁY CHỦ TRẢ VỀ 200 (THÀNH CÔNG)
      if (response.statusCode == 200) {
        _showSnackBar("Đăng ký thành công! Vui lòng đăng nhập.", Colors.green);
        Navigator.pop(context);
      } 
      // 👉 NẾU MÁY CHỦ BÁO LỖI (Bị trùng SĐT hoặc CCCD -> 400 Bad Request)
      else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body);
        _showSnackBar(errorData['message'] ?? "Dữ liệu đăng ký không hợp lệ!", Colors.red);
      } 
      // 👉 Xử lý các lỗi khác của Server
      else {
        _showSnackBar("Lỗi Server: ${response.statusCode}", Colors.red);
      }
    } catch (e) {
      _showSnackBar("Không thể kết nối đến máy chủ!", Colors.orange);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg), 
        backgroundColor: color,
        duration: const Duration(seconds: 3), // Cho thông báo hiện lâu hơn tí để đọc
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blueAccent), // Nút back màu xanh
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('TẠO TÀI KHOẢN', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                const SizedBox(height: 40),
                
                // 1. Ô Họ và tên
                TextField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    labelText: 'Họ và tên',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                
                // 2. Ô Số điện thoại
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
                
                // 3. Ô Mật khẩu
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Ô CCCD
                TextField(
                  controller: _cccdController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Số CCCD (12 chữ số)',
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Nút Chọn Ngày Sinh (được bọc viền cho đẹp)
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      _selectedDate == null 
                          ? "Chọn ngày sinh" 
                          : "Ngày sinh: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                      style: TextStyle(color: _selectedDate == null ? Colors.grey.shade700 : Colors.black87),
                    ),
                    leading: const Icon(Icons.calendar_today, color: Colors.grey),
                    trailing: const Icon(Icons.edit, size: 20, color: Colors.blueAccent),
                    onTap: () => _selectDate(context),
                  ),
                ),
                const SizedBox(height: 20),

                // 6. Chọn Giới tính
                Row(
                  children: [
                    const Text("Giới tính: ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Radio<int>(
                      value: 0, 
                      groupValue: _selectedGender, 
                      onChanged: (v) => setState(() => _selectedGender = v),
                    ),
                    const Text("Nam", style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 20),
                    Radio<int>(
                      value: 1, 
                      groupValue: _selectedGender, 
                      onChanged: (v) => setState(() => _selectedGender = v),
                    ),
                    const Text("Nữ", style: TextStyle(fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 30),
                
                // 7. Nút Đăng ký
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('ĐĂNG KÝ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}