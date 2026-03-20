import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class HistoryReportScreen extends StatefulWidget {
  const HistoryReportScreen({super.key});

  @override
  State<HistoryReportScreen> createState() => _HistoryReportScreenState();
}

class _HistoryReportScreenState extends State<HistoryReportScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: const Text("LỊCH SỬ & BÁO CÁO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("TỔNG QUAN THÁNG NÀY", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),
            
            // 👉 HÀNG 1: 2 Thẻ tóm tắt Huyết áp & BMI
            Row(
              children: [
                Expanded(child: _buildSummaryCard("Huyết áp TB", "120/80", "Bình thường", Icons.monitor_heart, Colors.green)),
                const SizedBox(width: 15),
                Expanded(child: _buildSummaryCard("BMI TB", "24.2", "Bình thường", Icons.monitor_weight, Colors.blue)),
              ],
            ),
            const SizedBox(height: 25),

            // 👉 HÀNG 2: Biểu đồ tần suất đo (Giả lập)
            const Text("TẦN SUẤT THEO DÕI", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),
            _buildActivityChart(),
            const SizedBox(height: 25),

            // 👉 HÀNG 3: Danh sách lịch sử gần nhất
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("LỊCH SỬ GẦN ĐÂY", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                TextButton(onPressed: () {}, child: const Text("Xem tất cả")),
              ],
            ),
            _buildRecentHistoryList(),
          ],
        ),
      ),
    );
  }

  // Thẻ tóm tắt ngắn gọn
  Widget _buildSummaryCard(String title, String value, String status, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 5),
          Text(status, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  // Biểu đồ cột thể hiện số lần đo trong tuần
  Widget _buildActivityChart() {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: SfCartesianChart(
        primaryXAxis: CategoryAxis(
          majorGridLines: const MajorGridLines(width: 0),
        ),
        primaryYAxis: NumericAxis(isVisible: false),
        tooltipBehavior: TooltipBehavior(enable: true, header: '', format: 'point.y lần đo'),
        series: <CartesianSeries>[
          ColumnSeries<ChartSampleData, String>(
            dataSource: [
              ChartSampleData('T2', 2), ChartSampleData('T3', 0), ChartSampleData('T4', 1),
              ChartSampleData('T5', 3), ChartSampleData('T6', 1), ChartSampleData('T7', 2), ChartSampleData('CN', 0),
            ],
            xValueMapper: (ChartSampleData data, _) => data.x,
            yValueMapper: (ChartSampleData data, _) => data.y,
            name: 'Số lần đo',
            color: const Color(0xFF0066CC),
            borderRadius: const BorderRadius.all(Radius.circular(5)),
            dataLabelSettings: const DataLabelSettings(isVisible: true),
          )
        ],
      ),
    );
  }

  // Danh sách các thao tác gần nhất
  Widget _buildRecentHistoryList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildHistoryTile(Icons.monitor_weight, "Cập nhật BMI", "24.2 - Bình thường", "Hôm nay, 14:12", Colors.blue),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _buildHistoryTile(Icons.monitor_heart, "Đo Huyết áp", "120/80 - Tốt", "Hôm qua, 08:30", Colors.green),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _buildHistoryTile(Icons.medication, "Uống thuốc", "Thuốc huyết áp", "12/03/2026", Colors.orange),
        ],
      ),
    );
  }

  Widget _buildHistoryTile(IconData icon, String title, String subtitle, String time, Color iconColor) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withValues(alpha: 0.1),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13)),
      trailing: Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
    );
  }
}

// Lớp hỗ trợ dữ liệu biểu đồ
class ChartSampleData {
  final String x;
  final double y;
  ChartSampleData(this.x, this.y);
}