import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  double _currentFlow = 0.0;
  double _totalFlow = 0.0;
  List<double> _flowHistory = [];
  late DatabaseReference dbRef;
  StreamSubscription<DatabaseEvent>? _dbSubscription;

  @override
  void initState() {
    super.initState();

    // ✅ Connect to correct Firebase region
    final FirebaseDatabase database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL:
      "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    dbRef = database.ref("WaterFlow");

    // 🔴 Listen for real-time changes
    _dbSubscription = dbRef.onValue.listen((DatabaseEvent event) {
      final snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);

        final flowRate = (data['FlowRate'] ?? 0).toDouble();
        final totalLiters = (data['TotalLiters'] ?? 0).toDouble();

        setState(() {
          _currentFlow = flowRate;
          _totalFlow = totalLiters;

          // Add to flow history
          _flowHistory.add(flowRate);
          if (_flowHistory.length > 10) _flowHistory.removeAt(0);
        });

        print("💧 FlowRate: $_currentFlow, Total: $_totalFlow");
      }
    });
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  Widget _buildFlowGraph() {
    double maxFlow = 3.5; // Adjust as needed
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Flow Rate History",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _flowHistory.map((flow) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: (flow / maxFlow) * 100,
                    decoration: BoxDecoration(
                      color: flow > 0 ? Colors.blue : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              "Recent 10 readings (L/min)",
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: Column(
        children: [
          // 🌊 Aqua Blue Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 90,
                ),
                const SizedBox(height: 12),
                const Text(
                  "AquaGuard",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // 🌡 Body Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Current Flow Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          "${_currentFlow.toStringAsFixed(2)} L/min",
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                        const Text("Current Flow",
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: const Icon(Icons.trending_up,
                                color: Colors.green),
                            title: const Text("Flow Rate"),
                            subtitle: Text(
                                "${_currentFlow.toStringAsFixed(2)} L/min"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading:
                            const Icon(Icons.water, color: Colors.blue),
                            title: const Text("Total Volume"),
                            subtitle:
                            Text("${_totalFlow.toStringAsFixed(2)} L"),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _buildFlowGraph(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
