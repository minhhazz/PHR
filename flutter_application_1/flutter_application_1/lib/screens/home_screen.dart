import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Thanh tiêu đề (AppBar) ẩn, dùng SafeArea để tránh tai thỏ
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER: Avatar và Lời chào
              _buildHeader(),
              const SizedBox(height: 30),

              // 2. CARD HUYẾT ÁP (Điểm nhấn)
              const Text("Chỉ số quan trọng", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _buildBloodPressureCard(),

              const SizedBox(height: 20),

              // 3. GRID CÁC CHỈ SỐ KHÁC (BMI, Thuốc)
              Row(
                children: [
                  Expanded(child: _buildInfoCard(
                    icon: FontAwesomeIcons.weightScale,
                    color: Colors.green,
                    title: "BMI",
                    value: "22.5",
                    unit: "Bình thường",
                  )),
                  const SizedBox(width: 15),
                  Expanded(child: _buildInfoCard(
                    icon: FontAwesomeIcons.pills,
                    color: Colors.orange,
                    title: "Nhắc thuốc",
                    value: "08:00",
                    unit: "Sáng nay",
                  )),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // 4. LỊCH KHÁM GẦN NHẤT
              const Text("Lịch khám sắp tới", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildAppointmentCard(),
            ],
          ),
        ),
      ),
      // Thanh điều hướng dưới cùng
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF1E88E5),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle, size: 40, color: Color(0xFF1E88E5)), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Hồ sơ"),
        ],
      ),
    );
  }

  // --- CÁC WIDGET CON (Tách ra cho gọn code) ---

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Xin chào,", style: TextStyle(color: Colors.grey, fontSize: 16)),
            Text("Nguyễn Văn A", 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5))),
          ],
        ),
        const CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage(""), // Ảnh đại diện giả lập
        )
      ],
    );
  }

  Widget _buildBloodPressureCard() {
    return Container(
      height: 220, // Tăng chiều cao để chứa biểu đồ
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("Huyết áp", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Icon(FontAwesomeIcons.heartPulse, color: Colors.red),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              Text("120/80", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(width: 5),
              Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text("mmHg", style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Biểu đồ demo (fl_chart)
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0, maxX: 5, minY: 100, maxY: 130,
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 110), FlSpot(1, 115), FlSpot(2, 112), 
                      FlSpot(3, 120), FlSpot(4, 118), FlSpot(5, 122),
                    ],
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.1)),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required Color color, required String title, required String value, required String unit}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(unit, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.calendar_month, color: Colors.blue),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("Tái khám Tim mạch", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("09:00 AM - Mai, 19/02", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}