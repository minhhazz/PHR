import 'package:flutter/material.dart';
import 'reminder/add_medication_screen.dart';
import 'setting/settings_screen.dart'; 
import 'reminder/add_appointment_screen.dart'; 
import 'reminder/reminders_list_screen.dart';
class ReminderMenuScreen extends StatelessWidget {
  const ReminderMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: const Text("Thêm Nhắc Nhở", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            const Text("Bạn muốn nhắc về việc gì ?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 30),
            
            // 👉 Nút 1: UỐNG THUỐC
           _buildMenuButton(context, "Uống thuốc", Icons.medication, () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AddMedicationScreen()));
            }),
            const SizedBox(height: 20),
            
            // 👉 Nút 2: ĐẶT LỊCH 
           _buildMenuButton(context, "Đặt lịch", Icons.event_available, () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const AddAppointmentScreen())
              );
            }),
            const SizedBox(height: 20),
            
            // 👉 Nút 3: XEM DANH SÁCH 
            _buildMenuButton(context, "Xem danh sách nhắc nhở", Icons.list_alt, () {
               Navigator.push(context, MaterialPageRoute(builder: (context) => const RemindersListScreen()));
            }),
          ],
        ),
      ),
      // 👉 THÊM THANH ĐIỀU HƯỚNG VÀO ĐÂY
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0066CC), size: 30),
            const SizedBox(width: 25),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  // THANH ĐIỀU HƯỚNG BÊN DƯỚI
  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))] 
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround, 
        children: [
          // Nút Home (Bấm để quay về trang chủ)
          IconButton(
            icon: const Icon(Icons.home, size: 30, color: Colors.grey),
            onPressed: () => Navigator.pop(context), 
          ),
          
          // Nút Thêm (Đang ở trang này nên hiện màu Xanh)
          const Icon(Icons.add, size: 30, color: Color(0xFF0066CC)),

          // Nút Thông báo
          const Icon(Icons.notifications, size: 30, color: Colors.grey),
          
          // Nút Cài đặt
          IconButton(
            icon: const Icon(Icons.settings, size: 30, color: Colors.grey),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()), // Mở Setting
              );
            },
          ),
        ]
      ),
    );
  }
}