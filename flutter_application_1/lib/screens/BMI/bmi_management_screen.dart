import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

class BmiChartData {
  final DateTime date;
  final double bmi;
  BmiChartData(this.date, this.bmi);
}

class BMIManagementScreen extends StatefulWidget {
  const BMIManagementScreen({super.key});
  
  @override
  State<BMIManagementScreen> createState() => _BMIManagementScreenState();
}

class _BMIManagementScreenState extends State<BMIManagementScreen> {
  double _currentBmi = 0.0;
  double _currentWeight = 0.0;
  String _bmiStatus = "Đang tải...";
  Color _statusColor = Colors.grey; 
  
  // 👉 THÊM: Biến lưu trữ CHÍNH XÁC ngày được chọn
  DateTime _selectedDate = DateTime.now();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  List<BmiChartData> _chartData = [];

  @override
  void initState() {
    super.initState();
    _fetchBMIByMonth();
  }

  void _updateStatus() {
    if (_currentBmi == 0) return;
    if (_currentBmi < 18.5) {
      _bmiStatus = "Gầy";
      _statusColor = Colors.blue;
    } else if (_currentBmi < 25) {
      _bmiStatus = "Bình thường";
      _statusColor = Colors.green;
    } else if (_currentBmi < 30) {
      _bmiStatus = "Thừa cân";
      _statusColor = Colors.orange;
    } else {
      _bmiStatus = "Béo phì";
      _statusColor = Colors.red;
    }
  }

  Future<void> _fetchBMIByMonth() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    if (userId == null) return;
    
    final url = Uri.parse('https://10.0.2.2:7299/api/HealthMetrics/history/$userId?month=$_selectedMonth&year=$_selectedYear');
    try {
      final response = await http.get(url);
      if (!mounted) return; 

      if (response.statusCode == 200) {
        final List<dynamic> dataList = jsonDecode(response.body);

        setState(() {
          if (dataList.isNotEmpty) {
            // 1. 👉 VẼ BIỂU ĐỒ BẰNG DATA CỦA CẢ THÁNG
            _chartData.clear(); 
            for (var item in dataList) {
              DateTime date = DateTime.parse(item['updated_at']);
              double bmiValue = double.tryParse(item['bmi'].toString()) ?? 0.0;
              _chartData.add(BmiChartData(date, bmiValue));
            }

            // 2. 👉 ĐỒNG HỒ CHỈ LẤY DATA CỦA ĐÚNG NGÀY ĐƯỢC CHỌN
            var dataOfSelectedDay = dataList.where((item) {
              DateTime date = DateTime.parse(item['updated_at']);
              return date.day == _selectedDate.day; 
            }).toList();

            if (dataOfSelectedDay.isNotEmpty) {
              final targetData = dataOfSelectedDay.last; // Lần đo cuối cùng của ngày đó
              _currentBmi = double.tryParse(targetData['bmi'].toString()) ?? 0.0;
              _currentWeight = double.tryParse(targetData['weight'].toString()) ?? 0.0;
              _updateStatus(); 
            } else {
              // Nếu chọn một ngày mà ngày đó không nhập số liệu
              _currentBmi = 0.0;
              _currentWeight = 0.0;
              _bmiStatus = "Chưa đo ngày này";
              _statusColor = Colors.grey;
            }

          } else {
            _currentBmi = 0.0;
            _currentWeight = 0.0;
            _bmiStatus = "Tháng này chưa đo";
            _statusColor = Colors.grey;
            _chartData.clear(); 
          }
        });
      } else {
        setState(() {
          _currentBmi = 0.0;
          _currentWeight = 0.0;
          _bmiStatus = "Tháng này chưa đo";
          _statusColor = Colors.grey;
          _chartData.clear();
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải BMI theo tháng: $e");
      if (!mounted) return; 
      setState(() {
        _currentBmi = 0.0;
        _currentWeight = 0.0;
        _bmiStatus = "Lỗi kết nối";
        _statusColor = Colors.grey;
        _chartData.clear();
      });
    }
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate, // 👉 Mở lịch đúng ngay ngày đang chọn
      firstDate: DateTime(2020), 
      lastDate: DateTime.now(), 
      helpText: "CHỌN NGÀY XEM CHI TIẾT",
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked; // Lưu lại ngày chính xác
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });
      _fetchBMIByMonth(); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0066CC),
        title: const Text("QUẢN LÝ BMI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _selectMonthYear(context), 
                icon: const Icon(Icons.calendar_month, color: Color(0xFF0066CC)),
                label: Text(
                  // 👉 SỬA: Hiện chi tiết Ngày/Tháng/Năm lên nút bấm
                  "Ngày ${_selectedDate.day}/${_selectedMonth}/${_selectedYear}", 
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

            _buildGaugeCard(),
            const SizedBox(height: 20),
            
            if (_chartData.isNotEmpty) ...[
              _buildChartCard(),
              const SizedBox(height: 20),
            ],

            _buildInfoCard(),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // CÁC WIDGET GIAO DIỆN Ở DƯỚI GIỮ NGUYÊN HOÀN TOÀN
  // ----------------------------------------------------

  Widget _buildGaugeCard() {
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          const Text("CHỈ SỐ TẠI NGÀY ĐÃ CHỌN", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          SizedBox(
            height: 250,
            child: SfRadialGauge(
              axes: <RadialAxis>[
                RadialAxis(
                  minimum: 10,
                  maximum: 40,
                  showLabels: false,
                  showTicks: false,
                  axisLineStyle: const AxisLineStyle(thickness: 0.15, thicknessUnit: GaugeSizeUnit.factor),
                  ranges: <GaugeRange>[
                    GaugeRange(startValue: 10, endValue: 18.5, color: Colors.blue, startWidth: 0.15, endWidth: 0.15, sizeUnit: GaugeSizeUnit.factor),
                    GaugeRange(startValue: 18.5, endValue: 25, color: Colors.green, startWidth: 0.15, endWidth: 0.15, sizeUnit: GaugeSizeUnit.factor),
                    GaugeRange(startValue: 25, endValue: 30, color: Colors.orange, startWidth: 0.15, endWidth: 0.15, sizeUnit: GaugeSizeUnit.factor),
                    GaugeRange(startValue: 30, endValue: 40, color: Colors.red, startWidth: 0.15, endWidth: 0.15, sizeUnit: GaugeSizeUnit.factor),
                  ],
                  pointers: <GaugePointer>[
                    NeedlePointer(
                      value: _currentBmi,
                      needleLength: 0.7,
                      needleColor: Colors.black87,
                      knobStyle: const KnobStyle(knobRadius: 0.08, color: Colors.black87),
                    )
                  ],
                  annotations: <GaugeAnnotation>[
                    GaugeAnnotation(
                      widget: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_currentBmi == 0 ? "--" : _currentBmi.toStringAsFixed(1), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                          Text("($_bmiStatus)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _statusColor)),
                        ],
                      ),
                      angle: 90,
                      positionFactor: 0.8,
                    )
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text("Cân nặng: ${_currentWeight == 0 ? "--" : _currentWeight.toStringAsFixed(1)} kg", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          )
        ],
      ),
    );
  }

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
          const Text("LỊCH SỬ THAY ĐỔI BMI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 10),
          SizedBox(
            height: 250,
            child: SfCartesianChart(
              primaryXAxis: DateTimeAxis(
                dateFormat: DateFormat('dd/MM'),
                intervalType: DateTimeIntervalType.days, 
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(
                minimum: 15, 
                maximum: 40, 
              ),
              tooltipBehavior: TooltipBehavior(enable: true, header: '', format: 'Ngày point.x: BMI point.y'),
              series: <CartesianSeries>[
                LineSeries<BmiChartData, DateTime>(
                  dataSource: _chartData,
                  xValueMapper: (BmiChartData data, _) => data.date,
                  yValueMapper: (BmiChartData data, _) => data.bmi,
                  name: 'BMI',
                  color: const Color(0xFF0066CC),
                  width: 3,
                  markerSettings: const MarkerSettings(isVisible: true, shape: DataMarkerType.circle), 
                  dataLabelSettings: const DataLabelSettings(isVisible: true), 
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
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
          _buildInfoRow(Icons.monitor_weight, "BMI hiện tại:", _currentBmi == 0 ? "--" : "${_currentBmi.toStringAsFixed(1)} ($_bmiStatus)", _statusColor),
          const SizedBox(height: 10),
          _buildInfoRow(Icons.scale, "Cân nặng:", _currentWeight == 0 ? "--" : "${_currentWeight.toStringAsFixed(1)} kg", Colors.black87),
          const SizedBox(height: 10),
          _buildInfoRow(Icons.flag, "Mục tiêu:", "Đạt 65 kg", Colors.blue), 
          const SizedBox(height: 15),
          const Text("*Kết hợp ăn uống và tập luyện để duy trì.", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color valueColor) {
    return Row(
      children: [
        Icon(icon, color: Colors.black87, size: 20),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(width: 5),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }
}