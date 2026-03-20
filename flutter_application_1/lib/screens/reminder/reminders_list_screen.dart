import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class RemindersListScreen extends StatefulWidget {
  const RemindersListScreen({super.key});

  @override
  State<RemindersListScreen> createState() => _RemindersListScreenState();
}

class _RemindersListScreenState extends State<RemindersListScreen> {
  List<dynamic> _medications = [];
  List<dynamic> _appointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final int userId = prefs.getInt('userId') ?? 0;

    try {
      final resMed = await http.get(Uri.parse('https://10.0.2.2:7299/api/Medications/user/$userId'));
      final resAppt = await http.get(Uri.parse('https://10.0.2.2:7299/api/Appointments/user/$userId'));

      if (resMed.statusCode == 200) {
        _medications = jsonDecode(resMed.body);
      } else {
        debugPrint("Lỗi tải thuốc: Mã ${resMed.statusCode}");
      }

      if (resAppt.statusCode == 200) {
        _appointments = jsonDecode(resAppt.body);
      } else {
        debugPrint("Lỗi tải lịch hẹn: Mã ${resAppt.statusCode}");
      }
      
    } catch (e) {
      debugPrint("Lỗi kết nối mạng: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteItem(String type, int id) async {
    final url = type == 'med' 
        ? 'https://10.0.2.2:7299/api/Medications/$id' 
        : 'https://10.0.2.2:7299/api/Appointments/$id';
    
    final res = await http.delete(Uri.parse(url));
    if (res.statusCode == 200) {
      _fetchData(); // Tải lại danh sách sau khi xóa
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã xóa thành công")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text("Nhắc nhở đã thêm", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: const Color(0xFF0066CC),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [Tab(text: "Thuốc uống"), Tab(text: "Lịch hẹn")],
          ),
        ),
        body: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildMedicationList(),
                  _buildAppointmentList(),
                ],
              ),
      ),
    );
  }

  Widget _buildMedicationList() {
    if (_medications.isEmpty) return const Center(child: Text("Chưa có nhắc nhở thuốc nào"));
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _medications.length,
      itemBuilder: (context, index) {
        final item = _medications[index];
        return Card(
          elevation: 2,
         margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.medication, color: Color(0xFF0066CC))),
            title: Text(item['drug_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Giờ: ${item['reminder_time']} | ${item['frequency']}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteItem('med', item['id']),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppointmentList() {
    if (_appointments.isEmpty) return const Center(child: Text("Chưa có lịch hẹn nào"));
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final item = _appointments[index];
        DateTime date = DateTime.parse(item['appointment_date']);
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFF1F8E9), child: Icon(Icons.calendar_today, color: Colors.green)),
            title: Text(item['doctor_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Ngày: ${DateFormat('dd/MM/yyyy').format(date)} | Giờ: ${item['time_slot']}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteItem('appt', item['id']),
            ),
          ),
        );
      },
    );
  }
}