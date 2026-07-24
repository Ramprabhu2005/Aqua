// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:intl/intl.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// class NotificationsScreen extends StatefulWidget {
//   const NotificationsScreen({super.key});
//
//   @override
//   State<NotificationsScreen> createState() => _NotificationsScreenState();
// }
//
// class _NotificationsScreenState extends State<NotificationsScreen> {
//   late DatabaseReference waterFlowRef;
//   final FlutterLocalNotificationsPlugin _localNotifications =
//   FlutterLocalNotificationsPlugin();
//
//   List<Map<String, dynamic>> _notifications = [];
//
//   bool _hasNotifiedStart = false;
//   bool _hasNotifiedStop = false;
//   String _currentStatus = "Fetching..."; // Shown in AppBar
//
//   @override
//   void initState() {
//     super.initState();
//     _setupNotifications();
//   }
//
//   /// 🔔 Initialize notifications and start Firebase listener
//   Future<void> _setupNotifications() async {
//     if (Platform.isAndroid) {
//       await Permission.notification.request();
//     }
//
//     const AndroidInitializationSettings androidSettings =
//     AndroidInitializationSettings('@mipmap/ic_launcher');
//     const InitializationSettings initSettings =
//     InitializationSettings(android: androidSettings);
//     await _localNotifications.initialize(initSettings);
//
//     // ✅ Use correct database region
//     final FirebaseDatabase database = FirebaseDatabase.instanceFor(
//       app: FirebaseDatabase.instance.app,
//       databaseURL:
//       "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
//     );
//
//     waterFlowRef = database.ref("WaterFlow");
//     _listenToFirebase();
//   }
//
//   /// 🧭 Listen to Firebase RTDB
//   void _listenToFirebase() {
//     waterFlowRef.onValue.listen((event) {
//       if (event.snapshot.value == null) return;
//       final data = Map<String, dynamic>.from(event.snapshot.value as Map);
//
//       final status = (data["Status"] ?? "OFF").toString().trim().toUpperCase();
//       final flowRate =
//           double.tryParse(data["FlowRate"]?.toString() ?? "0") ?? 0.0;
//       final total =
//           double.tryParse(data["TotalLiters"]?.toString() ?? "0") ?? 0.0;
//
//       setState(() {
//         _currentStatus = (status == "ON")
//             ? "💧 Water Flowing (${flowRate.toStringAsFixed(2)} L/min)"
//             : "🛑 Water Stopped (Total: ${total.toStringAsFixed(2)} L)";
//       });
//
//       String title = "Water Flow Update";
//       String message = "";
//
//       // ✅ One notification per ON/OFF cycle
//       if (status == "ON" && !_hasNotifiedStart) {
//         message =
//         "💧 Water started flowing!\nFlow Rate: ${flowRate.toStringAsFixed(2)} L/min";
//         _addNotification(title, message);
//         _showNotification(title, message);
//         _hasNotifiedStart = true;
//         _hasNotifiedStop = false;
//       } else if (status == "OFF" && !_hasNotifiedStop) {
//         message =
//         "🛑 Water stopped.\nTotal Used: ${total.toStringAsFixed(2)} L.";
//         _addNotification(title, message);
//         _showNotification(title, message);
//         _hasNotifiedStop = true;
//         _hasNotifiedStart = false;
//       }
//     });
//   }
//
//   /// 🔔 Display local push notification
//   Future<void> _showNotification(String title, String body) async {
//     const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
//       'water_alerts_channel',
//       'Water Flow Alerts',
//       channelDescription: 'Alerts when water starts or stops flowing',
//       importance: Importance.high,
//       priority: Priority.high,
//       playSound: true,
//       color: Colors.blue,
//     );
//
//     const NotificationDetails details =
//     NotificationDetails(android: androidDetails);
//
//     await _localNotifications.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       title,
//       body,
//       details,
//     );
//   }
//
//   /// 🧾 Store recent notifications
//   void _addNotification(String title, String message) {
//     final newNotification = {
//       "title": title,
//       "message": message,
//       "timestamp": DateTime.now(),
//     };
//
//     setState(() {
//       _notifications.insert(0, newNotification);
//       if (_notifications.length > 10) _notifications.removeLast();
//     });
//   }
//
//   /// 🧹 Clear all notifications
//   void _clearNotifications() {
//     setState(() {
//       _notifications.clear();
//     });
//     _localNotifications.cancelAll();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blue.shade50,
//       appBar: AppBar(
//         elevation: 2,
//         backgroundColor: Colors.blue.shade400,
//         title: Text(
//           _currentStatus,
//           style: const TextStyle(
//               fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
//         ),
//         centerTitle: true,
//         actions: [
//           if (_notifications.isNotEmpty)
//             IconButton(
//               icon: const Icon(Icons.delete_forever, color: Colors.white),
//               onPressed: _clearNotifications,
//               tooltip: 'Clear All',
//             ),
//         ],
//       ),
//       body: _notifications.isEmpty
//           ? const Center(
//         child: Text(
//           "No Notifications Yet 🔔",
//           style: TextStyle(fontSize: 16, color: Colors.black54),
//         ),
//       )
//           : ListView.builder(
//         itemCount: _notifications.length,
//         padding: const EdgeInsets.all(12),
//         itemBuilder: (context, index) {
//           final item = _notifications[index];
//           final formattedDate = DateFormat("dd MMM yyyy, hh:mm a")
//               .format(item["timestamp"]);
//
//           return Card(
//             shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16)),
//             elevation: 4,
//             margin:
//             const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
//             child: ListTile(
//               contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 20, vertical: 12),
//               leading: CircleAvatar(
//                 radius: 26,
//                 backgroundColor: Colors.blue.shade100,
//                 child: Icon(
//                   item["message"].toString().contains("stopped")
//                       ? Icons.stop_circle
//                       : Icons.water_drop,
//                   color: item["message"].toString().contains("stopped")
//                       ? Colors.red
//                       : Colors.blue,
//                   size: 28,
//                 ),
//               ),
//               title: Text(
//                 item["title"],
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blue,
//                 ),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(item["message"],
//                       style: const TextStyle(
//                           fontSize: 14, color: Colors.black87)),
//                   const SizedBox(height: 6),
//                   Text(formattedDate,
//                       style: const TextStyle(
//                           fontSize: 12, color: Colors.black54)),
//                 ],
//               ),
//               trailing: const Icon(Icons.check_circle,
//                   color: Colors.green, size: 20),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late DatabaseReference waterFlowRef;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  List<Map<String, dynamic>> _notifications = [];
  bool _hasNotifiedStart = false;
  bool _hasNotifiedStop = false;
  String _currentStatus = "Fetching...";

  @override
  void initState() {
    super.initState();
    _setupNotifications();
  }

  Future<void> _setupNotifications() async {
    if (Platform.isAndroid) {
      await Permission.notification.request();
    }

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
    InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);

    final FirebaseDatabase database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL:
      "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    waterFlowRef = database.ref("WaterFlow");
    _listenToFirebase();
  }

  void _listenToFirebase() {
    waterFlowRef.onValue.listen((event) {
      if (event.snapshot.value == null) return;
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);

      final status = (data["Status"] ?? "OFF").toString().trim().toUpperCase();
      final flowRate =
          double.tryParse(data["FlowRate"]?.toString() ?? "0") ?? 0.0;
      final total =
          double.tryParse(data["TotalLiters"]?.toString() ?? "0") ?? 0.0;

      setState(() {
        _currentStatus = (status == "ON")
            ? "💧 Water Flowing (${flowRate.toStringAsFixed(2)} L/min)"
            : "🛑 Water Stopped (Total: ${total.toStringAsFixed(2)} L)";
      });

      String title = "Water Flow Update";
      String message = "";

      if (status == "ON" && !_hasNotifiedStart) {
        message =
        "💧 Water started flowing!\nFlow Rate: ${flowRate.toStringAsFixed(2)} L/min";
        _addNotification(title, message);
        _showNotification(title, message);
        _hasNotifiedStart = true;
        _hasNotifiedStop = false;
      } else if (status == "OFF" && !_hasNotifiedStop) {
        message =
        "🛑 Water stopped.\nTotal Used: ${total.toStringAsFixed(2)} L.";
        _addNotification(title, message);
        _showNotification(title, message);
        _hasNotifiedStop = true;
        _hasNotifiedStart = false;
      }
    });
  }

  Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'water_alerts_channel',
      'Water Flow Alerts',
      channelDescription: 'Alerts when water starts or stops flowing',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      color: Colors.blue,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  void _addNotification(String title, String message) {
    final newNotification = {
      "title": title,
      "message": message,
      "timestamp": DateTime.now(),
    };

    setState(() {
      _notifications.insert(0, newNotification);
      if (_notifications.length > 10) _notifications.removeLast();
    });
  }

  void _clearNotifications() {
    setState(() {
      _notifications.clear();
    });
    _localNotifications.cancelAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        elevation: 3,
        backgroundColor: Colors.blue.shade400,
        centerTitle: true,
        title: Text(
          _currentStatus,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.white,
                size: 26,
              ),
              tooltip: 'Clear All',
              onPressed: _clearNotifications,
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(
        child: Text(
          "No Notifications Yet 🔔",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final item = _notifications[index];
          final formattedDate = DateFormat("dd MMM yyyy, hh:mm a")
              .format(item["timestamp"]);
          final isStopped =
          item["message"].toString().contains("stopped");

          return Card(
            elevation: 5,
            shadowColor:
            isStopped ? Colors.red.shade100 : Colors.blue.shade100,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            color: isStopped
                ? Colors.red.shade50
                : Colors.white, // soft tint for stop
            margin:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: isStopped
                        ? Colors.red.shade100
                        : Colors.blue.shade100,
                    child: Icon(
                      isStopped ? Icons.stop_circle : Icons.water_drop,
                      color:
                      isStopped ? Colors.red.shade600 : Colors.blue,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["title"],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isStopped
                                ? Colors.red.shade600
                                : Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item["message"],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
