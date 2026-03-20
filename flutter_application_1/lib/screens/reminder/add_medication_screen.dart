import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';
class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final TextEditingController _drugNameController = TextEditingController();
  final TextEditingController _intervalController = TextEditingController(); 
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  
  String _frequency = "Hàng ngày"; 
  final List<String> _weekDays = ['2', '3', '4', '5', '6', '7', 'CN'];
  final List<bool> _selectedDays = List.filled(7, false); 
  bool _isLoading = false;

  // 👉 DANH SÁCH THUỐC PHỔ BIẾN ĐỂ GỢI Ý
  final List<String> _commonDrugs = [
    'Paracetamol', 'Panadol', 'Ibuprofen', 'Amoxicillin', 'Alpha Choay',
    'Berberin', 'Decolgen', 'Tiffy', 'Oresol', 'Vitamin C', 'Aspirin',
    'Efferangan', 'Smecta', 'Omeprazole', 'Loratadine', 'Cefuroxim',
    'Sâm Angela', 'Hoạt huyết dưỡng não', 'Vitamin 3B', 'Men tiêu hóa'
  ];

  Future<void> _selectDate() async {
    final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _saveMedication() async {
    if (_isLoading) return;
    if (_drugNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập tên thuốc!"), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final int userId = prefs.getInt('userId') ?? 0;

    final String formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    
    List<String> selectedDaysList = [];
    for (int i = 0; i < 7; i++) {
      if (_selectedDays[i]) selectedDaysList.add(_weekDays[i]);
    }
    String daysOfWeek = selectedDaysList.join(',');

    int? intervalDays;
    if (_frequency == "Tùy chỉnh" && _intervalController.text.isNotEmpty) {
      intervalDays = int.tryParse(_intervalController.text);
    }

    final url = Uri.parse('https://10.0.2.2:7299/api/Medications');
    final Map<String, dynamic> body = {
      "user_id": userId,
      "drug_name": _drugNameController.text.trim(),
      "start_date": _selectedDate.toIso8601String(),
      "reminder_time": formattedTime,
      "frequency": _frequency,
      "interval_days": intervalDays,
      "days_of_week": daysOfWeek
    };

    try {
      final response = await http.post(url, headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
      
      if (response.statusCode == 200) {
        // 👉 1. LẤY ID THUỐC TỪ BACKEND ĐỂ LÀM ID BÁO THỨC
        final responseData = jsonDecode(response.body);
        final int medId = responseData['id'] ?? DateTime.now().millisecond;

        // 👉 2. TÍNH TOÁN THỜI GIAN ĐỔ CHUÔNG
        DateTime scheduledTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );

        // Nếu giờ chọn đã qua so với hiện tại, tự động dời sang ngày mai báo thức
        if (scheduledTime.isBefore(DateTime.now())) {
          scheduledTime = scheduledTime.add(const Duration(days: 1));
        }

        // 👉 3. GỌI LỆNH HẸN GIỜ ()
        await NotificationService().scheduleNotification(
          medId,
          "Đến giờ uống thuốc rồi!",
          "Nhớ uống thuốc: ${_drugNameController.text.trim()} nhé!",
          scheduledTime,
          _drugNameController.text.trim(), // Gửi tên thuốc làm payload để hiển thị trong Popup
        );

        if (!mounted) return;
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã lưu lịch và đặt báo thức thành công!"), backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi khi lưu dữ liệu!"), backgroundColor: Colors.red));
      }
    } catch (e) {
      debugPrint("Lỗi hệ thống chi tiết: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lỗi: $e"), 
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5), // Hiện 5 giây để Minh kịp đọc
        )
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Nhắc nhở uống thuốc", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0066CC),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0, centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // 👉 KHUNG NHẬP TÊN THUỐC THÔNG MINH (AUTOCOMPLETE)
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                // Nếu người dùng chưa gõ gì thì không hiện gợi ý
                if (textEditingValue.text.isEmpty) {
                  return const Iterable<String>.empty();
                }
                // Tìm những loại thuốc có chứa chữ người dùng vừa gõ (Không phân biệt hoa/thường)
                return _commonDrugs.where((String option) {
                  return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                });
              },
              onSelected: (String selection) {
                // Khi người dùng bấm chọn 1 dòng, lưu vào biến controller
                _drugNameController.text = selection;
              },
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                // Đồng bộ nội dung người dùng gõ vào biến gửi lên API
                textEditingController.addListener(() {
                  _drugNameController.text = textEditingController.text;
                });
                
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    hintText: "Nhập hoặc chọn tên thuốc",
                    suffixIcon: IconButton(icon: const Icon(Icons.camera_alt_outlined, color: Colors.grey), onPressed: () {}),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF0066CC))),
                  ),
                );
              },
              // Tùy chỉnh danh sách thả xuống cho đẹp mắt
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4.0,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 50, // Khớp với chiều ngang màn hình
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (BuildContext context, int index) {
                          final String option = options.elementAt(index);
                          return ListTile(
                            leading: const Icon(Icons.medical_services_outlined, color: Color(0xFF0066CC)),
                            title: Text(option, style: const TextStyle(fontWeight: FontWeight.w500)),
                            onTap: () => onSelected(option),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 25),

            // Thời gian nhắc
            const Text("Thời gian nhắc", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.all(15), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                      child: Row(children: [const Icon(Icons.calendar_month, color: Color(0xFF0066CC), size: 20), const SizedBox(width: 10), Text(DateFormat('dd/MM/yyyy').format(_selectedDate), style: const TextStyle(fontWeight: FontWeight.bold))]),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: InkWell(
                    onTap: _selectTime,
                    child: Container(
                      padding: const EdgeInsets.all(15), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                      child: Row(children: [const Icon(Icons.access_time, color: Color(0xFF0066CC), size: 20), const SizedBox(width: 10), Text(_selectedTime.format(context), style: const TextStyle(fontWeight: FontWeight.bold))]),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Tần suất
            const Text("Tần suất", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ["Hàng ngày", "Hàng tuần", "Tùy chỉnh"].map((option) {
                bool isSelected = _frequency == option;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? const Color(0xFF0066CC) : Colors.grey.shade200,
                        foregroundColor: isSelected ? Colors.white : Colors.black87,
                        elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => setState(() => _frequency = option),
                      child: Text(option, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 15),

            if (_frequency == "Tùy chỉnh")
              TextField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(hintText: "Nhập số ngày uống (VD: 3)", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.symmetric(horizontal: 15)),
              ),
            
            const SizedBox(height: 20),

            // Chọn ngày trong tuần
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                bool isSelected = _selectedDays[index];
                return GestureDetector(
                  onTap: () => setState(() => _selectedDays[index] = !_selectedDays[index]),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: isSelected ? const Color(0xFF0066CC) : Colors.grey.shade200,
                    child: Text(_weekDays[index], style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                );
              }),
            ),

            const SizedBox(height: 50),

            // Nút Lưu lại
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMedication,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0066CC), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Lưu lại", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}