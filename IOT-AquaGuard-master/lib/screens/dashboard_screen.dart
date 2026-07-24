import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  bool isWaterOn = false;
  double currentFlow = 0.0;
  double totalToday = 0.0;
  String statusText = "OFF";

  late AnimationController _waveController;
  late AnimationController _dropletController;
  late DatabaseReference dbRef;

  @override
  void initState() {
    super.initState();

    // ✅ Use your correct regional database URL
    final FirebaseDatabase database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL:
      "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    dbRef = database.ref("WaterFlow");

    // Wave animation
    _waveController =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    // Droplet animation
    _dropletController =
    AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();

    // ✅ Listen for live data updates from RTDB
    dbRef.onValue.listen((DatabaseEvent event) {
      final snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);

        // Safely extract double values
        currentFlow = (data['FlowRate'] ?? 0).toDouble();
        totalToday = (data['TotalLiters'] ?? 0).toDouble();
        statusText = (data['Status'] ?? "OFF").toString();
        isWaterOn = statusText.toUpperCase() == "ON";

        if (mounted) setState(() {});
        print("✅ Flow: $currentFlow, Total: $totalToday, Status: $statusText");
      } else {
        print("⚠️ No snapshot data found at WaterFlow node.");
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _dropletController.dispose();
    super.dispose();
  }

  // Logout user
  Future<void> _logoutUser() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String value,
    Color color = Colors.blue,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildWaveAnimation() {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.blue.shade50,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                painter: WavePainter(_waveController.value),
                child: Container(),
              );
            },
          ),
          Text(
            isWaterOn ? "💧 Water is Flowing" : "💧 Water is OFF",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropletsBackground() {
    return AnimatedBuilder(
      animation: _dropletController,
      builder: (context, child) {
        return CustomPaint(
          painter: DropletPainter(_dropletController.value),
          child: Container(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.lightBlueAccent],
                ),
              ),
              accountName: Text(
                FirebaseAuth.instance.currentUser?.email?.split('@')[0] ??
                    'User',
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(
                FirebaseAuth.instance.currentUser?.email ?? 'Anonymous',
                style: const TextStyle(color: Colors.white70),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.blue, size: 40),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.blue),
              title: const Text("Profile"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: _logoutUser,
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                "© 2025 Smart Water System",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue.shade400,
        title: const Text(
          "Smart Water Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          _buildDropletsBackground(),
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildWaveAnimation(),
                _buildCard(
                  icon: Icons.water_drop,
                  title: "Current Flow",
                  value: "${currentFlow.toStringAsFixed(5)} L/min",
                  color: Colors.blue,
                ),
                _buildCard(
                  icon: Icons.bar_chart,
                  title: "Total Today",
                  value: "${totalToday.toStringAsFixed(3)} Liters",
                  color: Colors.blue,
                ),
                _buildCard(
                  icon: Icons.info_outline,
                  title: "System Status",
                  value: statusText,
                  color: isWaterOn ? Colors.blue : Colors.blue.shade300,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Wave Painter
class WavePainter extends CustomPainter {
  final double animationValue;
  WavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blue.withOpacity(0.4);
    final path = Path();
    final double waveHeight = 15;
    final double waveLength = size.width / 1.5;

    path.moveTo(0, size.height / 2);

    for (double x = 0; x <= size.width; x++) {
      double y = sin((x / waveLength * 2 * pi) + (animationValue * 2 * pi)) *
          waveHeight +
          size.height / 2;
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) => true;
}

// Droplet Painter
class DropletPainter extends CustomPainter {
  final double animationValue;
  DropletPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blue.withOpacity(0.3);
    for (int i = 0; i < 8; i++) {
      double dx = (i * 50) % size.width + 20;
      double dy = (animationValue * size.height + i * 80) % size.height;
      canvas.drawCircle(Offset(dx, dy), 6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DropletPainter oldDelegate) => true;
}
