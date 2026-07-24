import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DatabaseReference waterFlowRef;
  late DatabaseReference historyRef;
  List<Map<String, dynamic>> historyList = [];

  @override
  void initState() {
    super.initState();

    // ✅ Connect to correct region
    final FirebaseDatabase database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL:
      "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    waterFlowRef = database.ref("WaterFlow");
    historyRef = database.ref("History");

    // 🔹 1. Listen to History node to show it live
    historyRef.onValue.listen((DatabaseEvent event) {
      final snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        final entries = data.values
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
            .reversed
            .toList(); // latest first

        setState(() {
          historyList = entries;
        });
      } else {
        setState(() {
          historyList = [];
        });
      }
    });

    // 🔹 2. Listen to WaterFlow node to capture ON events
    waterFlowRef.onValue.listen((DatabaseEvent event) async {
      final snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);

        final status = (data['Status'] ?? "OFF").toString().toUpperCase();
        final flow = double.tryParse(data['FlowRate'].toString()) ?? 0.0;
        final total = double.tryParse(data['TotalLiters'].toString()) ?? 0.0;

        if (status == "ON") {
          final now = DateTime.now();
          final formattedDate = DateFormat('yyyy-MM-dd').format(now);
          final formattedTime = DateFormat('hh:mm:ss a').format(now);

          // ✅ Push new record to Firebase
          await historyRef.push().set({
            "date": formattedDate,
            "time": formattedTime,
            "flowRate": flow,
            "totalLiters": total,
          });

          // ✅ Keep only last 10 entries
          final historySnap = await historyRef.get();
          if (historySnap.exists) {
            final data = Map<dynamic, dynamic>.from(historySnap.value as Map);
            if (data.length > 10) {
              final sortedKeys = data.keys.toList()..sort();
              for (int i = 0; i < data.length - 10; i++) {
                await historyRef.child(sortedKeys[i]).remove();
              }
            }
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00B4DB),
        centerTitle: true,
        title: const Text(
          "Flow History",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: historyList.isEmpty
            ? const Center(
          child: Text(
            "No recent flow history yet",
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        )
            : ListView.builder(
          itemCount: historyList.length,
          itemBuilder: (context, index) {
            final item = historyList[index];
            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.access_time,
                    color: Color(0xFF0083B0)),
                title: Text("${item['date']} • ${item['time']}"),
                subtitle: Text(
                  "Flow: ${item['flowRate']} L/min  |  Total: ${item['totalLiters']} L",
                  style:
                  const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
