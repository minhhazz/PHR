import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
class EditPersonalInfoScreen extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> currentData; // Nhận dữ liệu cũ để điền sẵn vào form

  const EditPersonalInfoScreen({super.key, required this.userId, required this.currentData});

  @override
  State<EditPersonalInfoScreen> createState() => _EditPersonalInfoScreenState();
}

class _EditPersonalInfoScreenState extends State<EditPersonalInfoScreen> {
  DateTime? _selectedDate;
  String _selectedGender = "Nam";
  final TextEditingController _cccdController = TextEditingController();
  final List<String> _genders = ['Nam', 'Nữ', 'Khác'];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Đổ dữ liệu cũ ra màn hình
    if (widget.currentData['dob'] != null) {
      _selectedDate = DateTime.parse(widget.currentData['dob']);
    }
    _cccdController.text = widget.currentData['cccd'] ?? "";
    
    // Xử lý giới tính từ số (0, 1, 2) sang chữ (Nữ, Nam, Khác)
    int? genderByte = widget.currentData['gender'];
    if (genderByte == 0) _selectedGender = "Nữ";
    else if (genderByte == 2) _selectedGender = "Khác";
  }

  // Hàm gọi API Cập nhật
  Future<void> _updateInfo() async {
    //LOGICKiểm tra độ dài CCCD trước khi chạy tiếp
    String cccdText = _cccdController.text.trim();
    if (cccdText.isNotEmpty && cccdText.length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Số CCCD phải bao gồm đúng 12 chữ số!"), 
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        )
      );
      return; // Dừng hàm lại, không gọi API nữa
    }
    setState(() => _isLoading = true);

    // Dịch lại Giới tính từ chữ sang số để gửi cho Backend
    int genderValue = 1;
    if (_selectedGender == "Nữ") genderValue = 0;
    else if (_selectedGender == "Khác") genderValue = 2;

    final url = Uri.parse('https://10.0.2.2:7299/api/Users/${widget.userId}/profile');
    
    // Gom dữ liệu: Thông tin cá nhân (mới) + Thông tin y tế (cũ)
    final Map<String, dynamic> body = {
      "dob": _selectedDate?.toIso8601String(),
      "gender": genderValue,
      "cccd": _cccdController.text,
      "blood_type": widget.currentData['blood_type'], // Giữ nguyên không sửa
      "allergies": widget.currentData['allergies'],   // Giữ nguyên không sửa
    };

    try {
      final response = await http.put(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
      if (response.statusCode == 200) {
        if (!mounted) return;
        Navigator.pop(context, true); // Đóng form và báo hiệu thành công
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cập nhật thành công!"), backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi cập nhật!"), backgroundColor: Colors.red));
      }
    } catch (e) {
      debugPrint("Lỗi: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Thông tin cá nhân", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.white, 
        elevation: 0, 
        iconTheme: const IconThemeData(color: Colors.black87)
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Ngày sinh", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _selectedDate ?? DateTime(2000), firstDate: DateTime(1930), lastDate: DateTime.now());
                if (picked != null) setState(() => _selectedDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_selectedDate == null ? "DD/MM/YYYY" : DateFormat('dd/MM/yyyy').format(_selectedDate!), style: const TextStyle(fontSize: 16)),
                  const Icon(Icons.calendar_month, color: Color(0xFF0066CC)),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            const Text("Giới tính", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
              value: _selectedGender, items: _genders.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _selectedGender = val!),
            ),
            const SizedBox(height: 20),

            const Text("CCCD", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _cccdController, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: "Nhập số Căn cước công dân", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateInfo,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0066CC), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("LƯU THAY ĐỔI", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}