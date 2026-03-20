import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditMedicalInfoScreen extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> currentData;

  const EditMedicalInfoScreen({super.key, required this.userId, required this.currentData});

  @override
  State<EditMedicalInfoScreen> createState() => _EditMedicalInfoScreenState();
}

class _EditMedicalInfoScreenState extends State<EditMedicalInfoScreen> {
  String? _selectedBloodType;
  final TextEditingController _allergiesController = TextEditingController();
  bool _isLoading = false;

  // Danh sách các dị ứng phổ biến đối với người Việt Nam
  final List<String> _commonAllergies = [
    'Hải sản', 'Lạc (Đậu phộng)', 'Trứng', 'Sữa', 'Penicillin', 'Kháng sinh', 'Phấn hoa', 'Bụi nhà', 'Lông chó mèo'
  ];
  
  // Danh sách lưu các mục đã chọn từ Chip
  List<String> _selectedChips = [];

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    _selectedBloodType = widget.currentData['blood_type'];
    
    // Lấy dữ liệu dị ứng cũ từ database
    String oldAllergies = widget.currentData['allergies'] ?? "";
    if (oldAllergies.toLowerCase() != "không" && oldAllergies.isNotEmpty) {
      _allergiesController.text = oldAllergies;
    }
  }

  // Hàm xử lý khi nhấn vào một Chip
  void _toggleAllergy(String allergy) {
    setState(() {
      if (_selectedChips.contains(allergy)) {
        _selectedChips.remove(allergy);
      } else {
        _selectedChips.add(allergy);
      }
    });
  }

  Future<void> _updateInfo() async {
    setState(() => _isLoading = true);

    // Gộp dữ liệu từ Chips và dữ liệu nhập tay trong TextField
    String customText = _allergiesController.text.trim();
    List<String> finalAllergiesList = [..._selectedChips];
    if (customText.isNotEmpty) finalAllergiesList.add(customText);

    // Nếu không có gì thì lưu là "Không"
    String finalAllergies = finalAllergiesList.isEmpty ? "Không" : finalAllergiesList.join(", ");

    final url = Uri.parse('https://10.0.2.2:7299/api/Users/${widget.userId}/profile');
    final Map<String, dynamic> body = {
      "blood_type": _selectedBloodType,
      "allergies": finalAllergies,
      "dob": widget.currentData['dob'],
      "gender": widget.currentData['gender'],
      "cccd": widget.currentData['cccd'],
    };

    try {
      final response = await http.put(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
      if (response.statusCode == 200) {
        if (!mounted) return;
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cập nhật thành công!"), backgroundColor: Colors.green));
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
        title: const Text("Thông tin y tế", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Nhóm máu", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
              hint: const Text("Chọn nhóm máu"), value: _selectedBloodType,
              items: _bloodTypes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _selectedBloodType = val),
            ),
            
            const SizedBox(height: 25),

            const Text("Tiền sử dị ứng", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text("Chọn nhanh các loại dị ứng phổ biến:", style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 10),
            
            // --- PHẦN LỰA CHỌN NHANH (CHIPS) ---
            Wrap(
              spacing: 8.0, // Khoảng cách ngang giữa các chip
              runSpacing: 4.0, // Khoảng cách dọc khi xuống dòng
              children: _commonAllergies.map((allergy) {
                final isSelected = _selectedChips.contains(allergy);
                return FilterChip(
                  label: Text(allergy),
                  selected: isSelected,
                  onSelected: (bool selected) => _toggleAllergy(allergy),
                  selectedColor: Colors.blue.shade100,
                  checkmarkColor: Colors.blue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.blue.shade700 : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 15),

            // --- PHẦN NHẬP THÊM (TEXTFIELD) ---
            const Text("Nhập dị ứng khác (nếu có):", style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 8),
            TextField(
              controller: _allergiesController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "VD: Phản ứng với tôm, cua cụ thể...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0066CC))),
              ),
            ),
            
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