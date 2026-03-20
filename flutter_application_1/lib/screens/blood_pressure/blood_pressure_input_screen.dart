import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
class BloodPressureInputScreen extends StatefulWidget {
  const BloodPressureInputScreen({super.key});

  @override
  State<BloodPressureInputScreen> createState() => _BloodPressureInputScreenState();
}

class _BloodPressureInputScreenState extends State<BloodPressureInputScreen> {
  // 1. Khai báo bộ điều khiển cho các ô nhập
  final TextEditingController _systolicController = TextEditingController(text: '120');
  final TextEditingController _diastolicController = TextEditingController(text: '80');
  final TextEditingController _dateController = TextEditingController(text: '5/2/2026');
  
  DateTime _selectedDate = DateTime.now();

  // 2. Hàm chọn ngày từ lịch
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  // 3. Hàm gửi dữ liệu về API .NET
  Future<void> _saveData() async {
    // Lấy userId đã lưu từ bộ nhớ máy khi đăng nhập thành công
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId'); 

    // Kiểm tra nếu chưa đăng nhập thì báo lỗi
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi: Không tìm thấy thông tin tài khoản!"), backgroundColor: Colors.orange),
      );
      return;
    }

    final url = Uri.parse('https://10.0.2.2:7299/api/BloodPressure/add');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserId": userId, // Sử dụng ID động theo từng tài khoản
          "Systolic": int.parse(_systolicController.text),
          "Diastolic": int.parse(_diastolicController.text),
          "MeasuredAt": _selectedDate.toIso8601String()
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lưu chỉ số thành công!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context,true); // Quay về Dashboard sau khi lưu
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi kết nối Server!"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Nhập liệu Huyết áp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildInputField(label: 'Tâm thu (Systolic)', controller: _systolicController, isNumber: true),
            const SizedBox(height: 20),
            _buildInputField(label: 'Tâm trương (Diastolic)', controller: _diastolicController, isNumber: true),
            const SizedBox(height: 20),
            _buildInputField(
              label: 'Ngày đo', 
              controller: _dateController, 
              suffixIcon: Icons.calendar_month,
              readOnly: true,
              onTap: () => _selectDate(context), // Mở lịch khi chạm vào
            ),
            const SizedBox(height: 40),
            
            // NÚT LƯU DỮ LIỆU
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0066CC),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('LƯU CHỈ SỐ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm tạo ô nhập liệu đã được nâng cấp để dùng Controller
  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    IconData? suffixIcon,
    bool isNumber = false,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF0066CC), width: 2),
            ),
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: const Color(0xFF0066CC)) : null,
          ),
        ),
      ],
    );
  }
}