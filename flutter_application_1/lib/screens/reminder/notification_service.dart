import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_application_1/main.dart'; 

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
    
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'), 
    );

    await _plugin.initialize(
      settings: initializationSettings, 
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        if (response.payload != null) {
          _showMedicationPopup(response.payload!);
        }
      },
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    // 👉 1. Xin quyền hiển thị thông báo
    await androidPlugin?.requestNotificationsPermission();

    // 👉 2. DÒNG BẮT BUỘC ĐỂ KHÔNG BỊ LỖI ĐỎ: Xin quyền báo thức chính xác
    await androidPlugin?.requestExactAlarmsPermission();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'med_reminder_v2', 
        'Nhắc nhở uống thuốc VIP',
        description: 'Kênh thông báo nhắc nhở uống thuốc',
        importance: Importance.max,
      ),
    );
  }

  Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledDate,
    String payload,
  ) async {
    final tz.TZDateTime tzDate = tz.TZDateTime(
      tz.local,
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      scheduledDate.hour,
      scheduledDate.minute,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'med_reminder_v2', 
          'Nhắc nhở uống thuốc VIP',
          channelDescription: 'Thông báo nhắc nhở uống thuốc',
          importance: Importance.max, 
          priority: Priority.high,
          icon: '@mipmap/ic_launcher', 
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  // Hàm hiển thị Popup UI
  void _showMedicationPopup(String tenThuoc) {
    final context = navigatorKey.currentContext;

    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false, 
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: const Row(
              children: [
                Icon(Icons.alarm, color: Colors.redAccent, size: 28),
                SizedBox(width: 10),
                Text("Nhắc nhở y tế", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            content: Text(
              "Đã đến giờ uống: $tenThuoc.\nBạn hãy uống thuốc ngay nhé!",
              style: const TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Để sau", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Đã xác nhận uống thuốc!"), backgroundColor: Colors.green),
                  );
                },
                child: const Text("Đã uống", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}