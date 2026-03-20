import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../home_screen.dart'; 

class ProfileSetupScreen extends StatefulWidget {
  final int userId;
  final String fullName; 
  
  const ProfileSetupScreen({super.key, required this.userId, required this.fullName});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  DateTime? _selectedDate;
  String? _selectedBloodType;
  String _selectedGender = "Nam"; 
  final TextEditingController _allergiesController = TextEditingController();

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _genders = ['Nam', 'Nữ', 'Khác']; 
  
  // Danh sách các dị ứng phổ biến
  final List<String> _commonAllergies = ['Hải sản', 'Lạc (Đậu phộng)', 'Trứng', 'Sữa', 'Penicillin', 'Phấn hoa', 'Bụi nhà', 'Lông chó mèo'];
  List<String> _selectedChips = [];

  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000), 
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
      helpText: "CHỌN NGÀY SINH",
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _toggleAllergy(String allergy) {
    setState(() {
      if (_selectedChips.contains(allergy)) _selectedChips.remove(allergy);
      else _selectedChips.add(allergy);
    });
  }

  Future<void> _submitProfile() async {
    if (_selectedDate == null || _selectedBloodType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng nhập Ngày sinh và Nhóm máu"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 👉 1. TẢI LẠI CCCD CŨ (Để API C# không ghi đè mất số CCCD đã đăng ký)
    String existingCccd = "";
    try {
      final getUrl = Uri.parse('https://10.0.2.2:7299/api/Users/${widget.userId}');
      final getRes = await http.get(getUrl);
      if (getRes.statusCode == 200) {
        final data = jsonDecode(getRes.body);
        existingCccd = data['cccd'] ?? "";
      }
    } catch (e) {
      debugPrint("Không lấy được CCCD cũ");
    }

    // 👉 2. XỬ LÝ DỮ LIỆU
    int genderValue = 1; 
    if (_selectedGender == "Nữ") genderValue = 0;
    else if (_selectedGender == "Khác") genderValue = 2;

    String customText = _allergiesController.text.trim();
    List<String> finalAllergiesList = [..._selectedChips];
    if (customText.isNotEmpty) finalAllergiesList.add(customText);
    String finalAllergies = finalAllergiesList.isEmpty ? "Không" : finalAllergiesList.join(", ");

    // 👉 3. GỬI LÊN API
    final url = Uri.parse('https://10.0.2.2:7299/api/Users/${widget.userId}/profile');
    final Map<String, dynamic> body = {
      "dob": _selectedDate!.toIso8601String(),
      "blood_type": _selectedBloodType,
      "allergies": finalAllergies,
      "gender": genderValue, 
      "cccd": existingCccd // Chuyền trả lại CCCD cũ vào đây
    };

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', widget.userId);
        await prefs.setString('fullName', widget.fullName);

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen(fullName: widget.fullName)),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi cập nhật hồ sơ!")));
      }
    } catch (e) {
      debugPrint("Lỗi gửi dữ liệu: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Bổ sung thông tin", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Hãy cung cấp thêm thông tin y tế để chúng tôi cá nhân hóa sổ sức khỏe cho bạn.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // 👉 1. NGÀY SINH
            const Text("Ngày sinh *", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedDate == null ? "DD/MM/YYYY" : DateFormat('dd/MM/yyyy').format(_selectedDate!), style: TextStyle(color: _selectedDate == null ? Colors.grey : Colors.black, fontSize: 16)),
                    const Icon(Icons.calendar_month, color: Color(0xFF0066CC)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 👉 2. GIỚI TÍNH
            const Text("Giới tính *", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
              value: _selectedGender,
              items: _genders.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (value) => setState(() => _selectedGender = value!),
            ),
            const SizedBox(height: 20),

            // 👉 3. NHÓM MÁU
            const Text("Nhóm máu *", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
              hint: const Text("Chọn nhóm máu"),
              value: _selectedBloodType,
              items: _bloodTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (value) => setState(() => _selectedBloodType = value),
            ),
            const SizedBox(height: 20),

            // 👉 4. DỊ ỨNG (UI THẺ BẤM)
            const Text("Tiền sử dị ứng", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Wrap(
              spacing: 8.0, runSpacing: 4.0,
              children: _commonAllergies.map((allergy) {
                final isSelected = _selectedChips.contains(allergy);
                return FilterChip(
                  label: Text(allergy),
                  selected: isSelected,
                  onSelected: (bool selected) => _toggleAllergy(allergy),
                  selectedColor: Colors.blue.shade100,
                  checkmarkColor: Colors.blue,
                  labelStyle: TextStyle(color: isSelected ? Colors.blue.shade700 : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _allergiesController,
              decoration: InputDecoration(
                hintText: "Nhập dị ứng khác (nếu có)",
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 40),

            // 👉 NÚT HOÀN THÀNH
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitProfile,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0066CC), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("VÀO TRANG CHỦ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}