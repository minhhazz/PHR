import 'package:flutter/material.dart';

class HealthCategorySelectionScreen extends StatelessWidget {
  final String title;
  final Widget inputScreen;
  final Widget chartScreen;

  const HealthCategorySelectionScreen({
    super.key,
    required this.title,
    required this.inputScreen,
    required this.chartScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Column(
          children: [
            // Nút Nhập chỉ số
            _buildSelectionCard(
              context,
              icon: Icons.sync,
              label: "Nhập chỉ số sức khỏe",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => inputScreen)),
            ),
            const SizedBox(height: 20),
            // Nút Biểu đồ
            _buildSelectionCard(
              context,
              icon: Icons.bar_chart,
              label: "Biểu đồ chỉ số sức khỏe",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => chartScreen)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.black87),
            const SizedBox(width: 20),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}