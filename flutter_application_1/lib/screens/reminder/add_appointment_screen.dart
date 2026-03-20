import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  final TextEditingController _noteController = TextEditingController();
  
  List<dynamic> _departments = [];
  List<dynamic> _doctors = [];
  int? _selectedDeptId;
  int? _selectedDoctorId;
  String? _selectedDoctorName;
  bool _isLoading = false;

  final List<String> _timeSlots = ["08:00", "10:00", "13:00", "15:00"];

  @override
  void initState() {
    super.initState();
    _fetchDepartments();
  }

  Future<void> _fetchDepartments() async {
    final res = await http.get(Uri.parse('https://10.0.2.2:7299/api/Doctors/departments'));
    if (res.statusCode == 200) setState(() => _departments = jsonDecode(res.body));
  }

  Future<void> _fetchDoctors(int deptId) async {
    setState(() { _doctors = []; _selectedDoctorId = null; });
    final res = await http.get(Uri.parse('https://10.0.2.2:7299/api/Doctors/by-department/$deptId'));
    if (res.statusCode == 200) setState(() => _doctors = jsonDecode(res.body));
  }

  Future<void> _submit() async {
    if (_selectedDoctorId == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng điền đủ thông tin!")));
      return;
    }
    
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final body = {
      "user_id": prefs.getInt('userId'),
      "appointment_date": _selectedDate.toIso8601String(),
      "time_slot": _selectedTime,
      "doctor_name": _selectedDoctorName,
      "notes": _noteController.text,
    };

    final res = await http.post(
      Uri.parse('https://10.0.2.2:7299/api/Appointments'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body)
    );

    if (res.statusCode == 200) {
       _showSuccessDialog();
    }
    setState(() => _isLoading = false);
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 15),
            const Text("ĐẶT LỊCH THÀNH CÔNG", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Bác sĩ: $_selectedDoctorName"),
            Text("Giờ: $_selectedTime - ${DateFormat('dd/MM/yyyy').format(_selectedDate)}"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text("QUAY LẠI TRANG CHỦ"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đặt lịch khám"), backgroundColor: const Color(0xFF0066CC), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Chọn khoa khám *", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<int>(
              value: _selectedDeptId,
              items: _departments.map((d) => DropdownMenuItem<int>(value: d['id'], child: Text(d['department_name']))).toList(),
              onChanged: (val) {
                setState(() => _selectedDeptId = val);
                if (val != null) _fetchDoctors(val);
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            const Text("Chọn bác sĩ *", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<int>(
              value: _selectedDoctorId,
              hint: const Text("Chọn khoa trước"),
              items: _doctors.map((d) => DropdownMenuItem<int>(value: d['id'], child: Text(d['doctor_name']))).toList(),
              onChanged: _selectedDeptId == null ? null : (val) {
                setState(() {
                  _selectedDoctorId = val;
                  _selectedDoctorName = _doctors.firstWhere((d) => d['id'] == val)['doctor_name'];
                });
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            const Text("Ngày khám", style: TextStyle(fontWeight: FontWeight.bold)),
            CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime(2027),
              onDateChanged: (date) => setState(() => _selectedDate = date),
            ),
            const Text("Giờ khám", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _timeSlots.map((time) => ChoiceChip(
                label: Text(time),
                selected: _selectedTime == time,
                onSelected: (val) => setState(() => _selectedTime = time),
                selectedColor: const Color(0xFF0066CC),
                labelStyle: TextStyle(color: _selectedTime == time ? Colors.white : Colors.black),
              )).toList(),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0066CC)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("XÁC NHẬN LỊCH HẸN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}