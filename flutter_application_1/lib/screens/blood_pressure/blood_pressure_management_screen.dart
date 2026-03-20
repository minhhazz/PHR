import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';

// 1. Tạo class Model để chứa dữ liệu Huyết áp
class BPData {
  final DateTime date;
  final int systolic;
  final int diastolic;

  BPData(this.date, this.systolic, this.diastolic);
}

class BloodPressureManagementScreen extends StatefulWidget {
  const BloodPressureManagementScreen({super.key});

  @override
  State<BloodPressureManagementScreen> createState() => _BloodPressureManagementScreenState();
}

class _BloodPressureManagementScreenState extends State<BloodPressureManagementScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  
  List<BPData> _chartData = []; // Danh sách chứa các điểm trên biểu đồ
  bool _isLoading = true; // Biến tạo hiệu ứng xoay tròn khi đang tải

  @override
  void initState() {
    super.initState();
    _fetchBPHistory();
  }

  // 2. Hàm gọi API lấy danh sách Huyết áp
  Future<void> _fetchBPHistory() async {
    setState(() { _isLoading = true; });
    
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    if (userId == null) return;

    // LƯU Ý: Đổi 10.0.2.2 thành IP máy tính nếu bạn cắm cáp máy thật nhé!
    final url = Uri.parse('https://10.0.2.2:7299/api/BloodPressure/history/$userId?month=$_selectedMonth&year=$_selectedYear');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        setState(() {
          // Gói dữ liệu JSON thành danh sách các điểm BPData để vẽ biểu đồ
          _chartData = data.map((item) {
            return BPData(
              DateTime.parse(item['measured_at']),
              item['systolic'] as int,
              item['diastolic'] as int,
            );
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _chartData = []; // Không có dữ liệu thì cho mảng rỗng
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải biểu đồ Huyết áp: $e");
      setState(() { _chartData = []; _isLoading = false; });
    }
  }

  // 3. Hàm chọn Tháng / Năm
  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear, _selectedMonth),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: "CHỌN THÁNG THEO DÕI",
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });
      _fetchBPHistory(); // Tải lại biểu đồ
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: const Text("QUẢN LÝ HUYẾT ÁP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 👉 Nút chọn tháng
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _selectMonthYear(context),
                    icon: const Icon(Icons.calendar_month, color: Color(0xFF0066CC)),
                    label: Text(
                      "Tháng $_selectedMonth/$_selectedYear",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0066CC)),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shadowColor: Colors.black12,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // 👉 Card chứa Biểu đồ
                _buildChartCard(),
                const SizedBox(height: 15),

                // 👉 Card chứa Bảng Tổng kết
                _buildSummaryCard(),
              ],
            ),
          ),
    );
  }

  // 4. Widget Vẽ Biểu Đồ Đường (Line Chart)
  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          const Text("Biểu đồ Huyết áp", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
          const SizedBox(height: 10),
          
          _chartData.isEmpty 
          ? const Padding(
              padding: EdgeInsets.all(40.0),
              child: Text("Không có dữ liệu trong tháng này", style: TextStyle(color: Colors.grey)),
            )
          : SizedBox(
              height: 350,
              child: SfCartesianChart(
                primaryXAxis: DateTimeAxis(
                  dateFormat: DateFormat('dd/MM'), 
                  intervalType: DateTimeIntervalType.days,
                  majorGridLines: const MajorGridLines(width: 0), 
                ),
                primaryYAxis: NumericAxis(
                  minimum: 50,  
                  maximum: 180, 
                  interval: 20, 
                  labelFormat: '{value}',
                ),
                // Đưa chú thích lên trên theo thiết kế
                legend: Legend(isVisible: true, position: LegendPosition.top, alignment: ChartAlignment.center),
                tooltipBehavior: TooltipBehavior(enable: true), 
                series: <CartesianSeries<BPData, DateTime>>[
                  // DÂY ĐỎ: Tâm thu (SYS)
                  LineSeries<BPData, DateTime>(
                    name: 'Tâm thu',
                    dataSource: _chartData,
                    xValueMapper: (BPData bp, _) => bp.date,
                    yValueMapper: (BPData bp, _) => bp.systolic,
                    color: Colors.red,
                    markerSettings: const MarkerSettings(isVisible: true), 
                  ),
                  // DÂY XANH: Tâm trương (DIA)
                  LineSeries<BPData, DateTime>(
                    name: 'Tâm trương',
                    dataSource: _chartData,
                    xValueMapper: (BPData bp, _) => bp.date,
                    yValueMapper: (BPData bp, _) => bp.diastolic,
                    color: Colors.blue,
                    markerSettings: const MarkerSettings(isVisible: true),
                  )
                ],
              ),
            ),
        ],
      ),
    );
  }

  // 5. Widget Thẻ Tổng Kết giống bản thiết kế
  Widget _buildSummaryCard() {
    if (_chartData.isEmpty) return const SizedBox();

    // Thuật toán tính toán các chỉ số
    int sumSys = 0;
    int sumDia = 0;
    int highWarnings = 0;

    for (var item in _chartData) {
      sumSys += item.systolic;
      sumDia += item.diastolic;
      // Đếm số lần huyết áp cao (Tâm thu >= 140 hoặc Tâm trương >= 90)
      if (item.systolic >= 140 || item.diastolic >= 90) {
        highWarnings++;
      }
    }

    // Chia trung bình
    int avgSys = (sumSys / _chartData.length).round();
    int avgDia = (sumDia / _chartData.length).round();
    
    // Tính tần suất đo (Lấy số lần đo chia cho tổng số ngày trong tháng đó)
    int daysInMonth = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
    double freq = _chartData.length / daysInMonth;

    // Phân loại màu sắc cho Huyết áp TB
    String statusTB = "Bình thường";
    Color colorTB = Colors.green;
    if (avgSys >= 140 || avgDia >= 90) {
      statusTB = "Cao";
      colorTB = Colors.red;
    } else if (avgSys <= 90 || avgDia <= 60) {
      statusTB = "Thấp";
      colorTB = Colors.blue;
    }

    // Vẽ giao diện Thẻ
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dòng 1: Huyết áp TB
          _buildSummaryRow(
            icon: Icons.favorite,
            title: "Huyết áp TB:",
            valueWidget: RichText(
              text: TextSpan(
                style: const TextStyle(fontFamily: 'sans-serif'),
                children: [
                  TextSpan(text: "$avgSys/$avgDia ", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorTB)),
                  const TextSpan(text: "mmHg ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  TextSpan(text: "($statusTB)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colorTB)),
                ],
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 5), child: Divider()),
          
          // Dòng 2: Tần suất
          _buildSummaryRow(
            icon: Icons.person,
            title: "Tần suất đo TB:",
            valueWidget: Text("${freq.toStringAsFixed(1)} lần/ngày", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 5), child: Divider()),
          
          // Dòng 3: Cảnh báo
          _buildSummaryRow(
            icon: Icons.warning_amber_rounded,
            title: "Cảnh báo cao:",
            valueWidget: Text("$highWarnings lần", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
          ),
          
          const SizedBox(height: 15),
          const Text("*Nghỉ ngơi và đo lại nếu quá cao.", style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.black87)),
        ],
      ),
    );
  }

  // Widget hỗ trợ vẽ từng dòng trong Thẻ Tổng Kết
  Widget _buildSummaryRow({required IconData icon, required String title, required Widget valueWidget}) {
    return Row(
      children: [
        Icon(icon, size: 35, color: Colors.black87),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
            const SizedBox(height: 2),
            valueWidget,
          ],
        ),
      ],
    );
  }
}