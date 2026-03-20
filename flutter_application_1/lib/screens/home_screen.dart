import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Chart _history/history_report_screen.dart' show HistoryReportScreen;
import 'blood_pressure/blood_pressure_input_screen.dart';
import 'BMI/bmi_screen.dart'; 
import 'forward_page_blood_pressure.dart';
import 'blood_pressure/blood_pressure_management_screen.dart';
import 'BMI/bmi_management_screen.dart';
import 'profile/profile_screen.dart';
import 'setting/settings_screen.dart';
import 'reminder_menu_screen.dart'; 
import '../login/login_screen.dart'; // Để dùng cho nút Đăng xuất
import 'reminder/reminders_list_screen.dart'; // Để dùng cho nút Lịch uống thuốc
import 'emergency_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final String fullName; 
  const HomeScreen({super.key, required this.fullName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- BIẾN CHO HUYẾT ÁP ---
  String _latestBP = "--/--"; 
  String _bpStatus = "(Chưa có)";  
  Color _bpColor = Colors.grey;

  // --- BIẾN CHO BMI ---
  String _bmiValue = "--.-"; 
  String _bmiStatus = "(Chưa có)"; 
  Color _bmiColor = Colors.grey; 
  
  // --- BIẾN CHO UỐNG THUỐC ---
  String _upcomingMedicationMsg = "Đang tải lịch...";

  @override
  void initState() {
    super.initState();
    _fetchLatestBP(); 
    _fetchLatestBMI(); 
    _fetchUpcomingMedication(); // 👉 Tự động gọi API lấy thuốc khi mở màn hình
  }

  // ==========================================
  // LOGIC XỬ LÝ HUYẾT ÁP
  // ==========================================
  Future<void> _fetchLatestBP() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId'); 

    if (userId == null) return;

    final url = Uri.parse('https://10.0.2.2:7299/api/BloodPressure/latest/$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        setState(() {
          int sys = data['systolic'] ?? 0;
          int dia = data['diastolic'] ?? 0;
          
          _latestBP = "$sys/$dia";
          _updateBpStatus(sys, dia); // Phân loại màu sắc
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải chỉ số Huyết áp: $e");
    }
  }

  // Hàm phân loại chỉ số Huyết áp
  void _updateBpStatus(int sys, int dia) {
    if (sys >= 140 || dia >= 90) {
      _bpStatus = "(Cao)";
      _bpColor = Colors.red;
    } else if (sys <= 90 || dia <= 60) {
      _bpStatus = "(Thấp)";
      _bpColor = Colors.blue;
    } else {
      _bpStatus = "(Bình thường)";
      _bpColor = Colors.green;
    }
  }

  // ==========================================
  // LOGIC XỬ LÝ BMI
  // ==========================================
  Future<void> _fetchLatestBMI() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    if (userId == null) return;

    final url = Uri.parse('https://10.0.2.2:7299/api/HealthMetrics/latest/$userId'); 
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        double bmi = double.tryParse(data['bmi'].toString()) ?? 0.0;
        
        setState(() {
          _bmiValue = bmi.toStringAsFixed(1); 
          _updateBmiStatus(bmi); 
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải BMI: $e");
    }
  }

  // Hàm phân loại chỉ số BMI
  void _updateBmiStatus(double bmi) {
    if (bmi < 18.5) {
      _bmiStatus = "(Gầy)";
      _bmiColor = Colors.orange;
    } else if (bmi < 25) {
      _bmiStatus = "(Bình thường)"; 
      _bmiColor = Colors.green;
    } else {
      _bmiStatus = "(Thừa cân)";
      _bmiColor = Colors.red;
    }
  }

  // ==========================================
  // 👉 LOGIC XỬ LÝ UỐNG THUỐC
  // ==========================================
  Future<void> _fetchUpcomingMedication() async {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('userId');
    if (userId == null) return;

    final url = Uri.parse('https://10.0.2.2:7299/api/Medications/upcoming/$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _upcomingMedicationMsg = data['message'] ?? "Bạn không có lịch uống thuốc.";
          });
        }
      } else {
        if (mounted) setState(() => _upcomingMedicationMsg = "Chưa có lịch uống thuốc.");
      }
    } catch (e) {
      debugPrint("Lỗi tải lịch thuốc: $e");
      if (mounted) setState(() => _upcomingMedicationMsg = "Không thể tải lịch uống thuốc.");
    }
  }

  // ==========================================
  // GIAO DIỆN NGƯỜI DÙNG (UI)
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: _buildDrawer(context), 
      body: Column(
        children: [
          _buildHeader(), 
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                _buildBloodPressureCard(context),
                const SizedBox(height: 15),
                _buildBMICard(),
                const SizedBox(height: 15),
                _buildPillCard(), // 👉 Gọi thẻ thuốc đã được nâng cấp
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ==========================================
  // GIAO DIỆN DRAWER (MENU BÊN TRÁI)
  // ==========================================
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // 1. Dòng trên cùng: Nút Menu & Nút Đóng
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(icon: const Icon(Icons.menu, color: Colors.blue), onPressed: (){}),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black87),
                    onPressed: () => Navigator.pop(context), // Đóng Drawer
                  ),
                ],
              ),
            ),

            // 2. Thẻ Profile
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.purple.shade100,
                    child: const Icon(Icons.person, color: Colors.purple),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 2),
                        const Text("Sổ sức khỏe cá nhân", style: TextStyle(fontSize: 11, color: Colors.black54)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 15),

            // 3. DANH SÁCH CÁC CHỨC NĂNG TRONG MENU
            
            // Chuyển đến Huyết Áp
            _buildDrawerItem(icon: Icons.monitor_heart, title: "Quản lý Huyết áp", onTap: () {
              Navigator.pop(context); // Đóng menu
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => const HealthCategorySelectionScreen(
                  title: "Huyết áp",
                  inputScreen: BloodPressureInputScreen(),
                  chartScreen: BloodPressureManagementScreen(),
                ),
              )).then((_) => _fetchLatestBP()); // Tải lại sau khi quay về
            }),
            
            // Chuyển đến BMI
            _buildDrawerItem(icon: Icons.monitor_weight, title: "Quản lý cân nặng", onTap: () {
              Navigator.pop(context); // Đóng menu
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => const HealthCategorySelectionScreen(
                  title: "BMI",
                  inputScreen: BMIInputScreen(),
                  chartScreen: BMIManagementScreen(),
                ),
              )).then((_) => _fetchLatestBMI()); // Tải lại sau khi quay về
            }),
            
            //  Chuyển đến Danh sách nhắc nhở
            _buildDrawerItem(icon: Icons.medication, title: "Lịch uống thuốc hàng ngày", onTap: () {
              Navigator.pop(context); // Đóng menu
              Navigator.push(context, MaterialPageRoute(builder: (context) => const RemindersListScreen()))
                .then((_) => _fetchUpcomingMedication()); // Tải lại thẻ thuốc sau khi quay về
            }),
            
            // Chuyển đến Cài đặt
            _buildDrawerItem(icon: Icons.settings, title: "Cài đặt và bảo mật", onTap: () {
              Navigator.pop(context); // Đóng menu
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            }),
            
            // Nút Lịch sử 
           _buildDrawerItem(icon: Icons.receipt_long, title: "Lịch sử và báo cáo", onTap: () {
              Navigator.pop(context); // Nhớ đóng menu lại trước khi chuyển trang
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const HistoryReportScreen())
              );
            }),
            _buildDrawerItem(
              icon: Icons.medical_information, 
              title: "Cài đặt SOS Khẩn cấp", 
              onTap: () {
                Navigator.pop(context); // Đóng menu trượt lại
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const EmergencySettingsScreen())
                );
              }
            ),
            const Spacer(), 
            
            // Nút Đăng xuất (Xóa phiên đăng nhập và đẩy về màn hình Login)
            _buildDrawerItem(
              icon: Icons.logout, 
              title: "Đăng xuất", 
              showArrow: false, 
              onTap: () async {
                // Xóa bộ nhớ đăng nhập
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear(); 
                
                if (!context.mounted) return;
                // pushAndRemoveUntil: Chuyển về Login và XÓA SẠCH lịch sử trang (không cho bấm Back để quay lại màn hình chính)
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              }
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Widget hỗ trợ vẽ từng dòng trong Menu
  Widget _buildDrawerItem({
    required IconData icon, 
    required String title, 
    bool showArrow = true, 
    required VoidCallback onTap
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: showArrow ? const Icon(Icons.chevron_right, size: 20, color: Colors.black54) : null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 25),
    );
  }

  // PHẦN HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 40),
      decoration: const BoxDecoration(
        color: Color(0xFF0066CC),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 👉 Dùng Builder để lấy đúng context mở Drawer
              Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                    onPressed: () {
                      Scaffold.of(context).openDrawer(); // Mở Menu
                    },
                  );
                }
              ),
              const Icon(Icons.notifications_none, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
            GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    backgroundImage: AssetImage("assets/images/avatar.png"),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.fullName, 
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Sổ sức khỏe cá nhân', style: TextStyle(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // THẺ HUYẾT ÁP
  Widget _buildBloodPressureCard(BuildContext context) {
    return GestureDetector(
      onTap: () async {
         await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HealthCategorySelectionScreen(
              title: "Huyết áp",
              inputScreen: BloodPressureInputScreen(), 
              chartScreen: BloodPressureManagementScreen(), 
            ),
          ),
        );
         _fetchLatestBP();
      },
      child: _buildBaseCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardTitle(icon: Icons.monitor_heart, iconColor: Colors.black87, title: 'Huyết áp'),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _latestBP, 
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _bpColor), 
                ),
                const SizedBox(width: 5),
                const Text('mmHg', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(width: 10),
                Text(
                  _bpStatus, 
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _bpColor), 
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // THẺ BMI
  Widget _buildBMICard() {
    return GestureDetector(
      onTap: () async {
         await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const HealthCategorySelectionScreen(
              title: "BMI",
              inputScreen: BMIInputScreen(), 
              chartScreen: BMIManagementScreen(), 
            ),
          ),
        );
         _fetchLatestBMI();
        
      },
      child: _buildBaseCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          _buildCardTitle(icon: Icons.monitor_weight, iconColor: Colors.black87, title: 'BMI'),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _bmiValue,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _bmiColor),
                ),
                const SizedBox(width: 5),
                Text(
                  _bmiStatus,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bmiColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 👉 THẺ UỐNG THUỐC ĐÃ ĐƯỢC NÂNG CẤP
  Widget _buildPillCard() {
    return GestureDetector(
      onTap: () async {
         // Chuyển sang màn hình danh sách thuốc và chờ quay lại
         await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RemindersListScreen()),
        );
        // Sau khi ở màn hình danh sách quay về, tải lại thẻ thuốc
        _fetchUpcomingMedication();
      },
      child: _buildBaseCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
           _buildCardTitle(icon: Icons.medication, iconColor: Colors.black87, title: 'Uống thuốc'),
            const SizedBox(height: 10),
            // Hiển thị dữ liệu thực tế lấy từ API
            Text(
              _upcomingMedicationMsg, 
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54)
            ),
          ],
        ),
      ),
    );
  }

  // Widget hỗ trợ vẽ khung card chung
  Widget _buildBaseCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: child,
    );
  }

  // Widget hỗ trợ vẽ tiêu đề card
  Widget _buildCardTitle({required IconData icon, required Color iconColor, required String title}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [Icon(icon, color: iconColor, size: 20), const SizedBox(width: 10), Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
        const Icon(Icons.chevron_right, color: Colors.black54),
      ],
    );
  }
  
  // THANH ĐIỀU HƯỚNG BÊN DƯỚI
  Widget _buildBottomNav() {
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
          // 1. Nút Home (Trang chủ)
          const Icon(Icons.home, color: Color(0xFF0066CC), size: 30), 

          // 2. Nút Thêm Nhắc nhở
          IconButton(
            icon: const Icon(Icons.add, size: 30, color: Colors.grey),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReminderMenuScreen()),
              ).then((_) {
                 // Cập nhật lại Home sau khi thêm dữ liệu từ dấu +
                 _fetchLatestBP();
                 _fetchLatestBMI();
                 _fetchUpcomingMedication();
              });
            },
          ),
          
          // 3.  Nút Lịch sử & Báo cáo 
          IconButton(
            icon: const Icon(Icons.analytics, size: 30, color: Colors.grey), 
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryReportScreen()),
              );
            },
          ),

          // 4. Nút Cài đặt (Settings)
          IconButton(
            icon: const Icon(Icons.settings, size: 30, color: Colors.grey),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ]
      ),
    );
  }
}