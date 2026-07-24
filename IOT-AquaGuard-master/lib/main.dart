// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'screens/splash_screen.dart';
// import 'screens/onboarding_screen.dart';
// import 'screens/home_screen.dart';
// import 'screens/no_internet_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(const WaterFlowApp());
// }
//
// class WaterFlowApp extends StatelessWidget {
//   const WaterFlowApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Water Flow Monitor',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
//         scaffoldBackgroundColor: Colors.white,
//       ),
//       home: const SplashWrapper(),
//     );
//   }
// }
//
// class SplashWrapper extends StatefulWidget {
//   const SplashWrapper({super.key});
//
//   @override
//   State<SplashWrapper> createState() => _SplashWrapperState();
// }
//
// class _SplashWrapperState extends State<SplashWrapper> {
//   @override
//   void initState() {
//     super.initState();
//     _startAfterSplash();
//   }
//
//   Future<void> _startAfterSplash() async {
//     // Wait for splash animation (2 sec)
//     await Future.delayed(const Duration(seconds: 2));
//
//     // Check Internet connectivity reliably
//     bool hasInternet = await _checkInternet();
//
//     if (!mounted) return;
//
//     if (!hasInternet) {
//       // Navigate to No Internet screen
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const NoInternetScreen()),
//       );
//       return;
//     }
//
//     // Check if user is logged in
//     final user = FirebaseAuth.instance.currentUser;
//
//     if (user != null) {
//       // User is logged in → go to Home
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const HomeScreen()),
//       );
//     } else {
//       // Not logged in → go to Onboarding
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const OnboardingScreen()),
//       );
//     }
//   }
//
//   // Reliable Internet check by pinging Google
//   Future<bool> _checkInternet() async {
//     try {
//       final result = await InternetAddress.lookup('google.com')
//           .timeout(const Duration(seconds: 5));
//       if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//         return true;
//       }
//     } catch (_) {}
//     return false;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return const SplashScreen();
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/no_internet_screen.dart';
import 'screens/notifications_screen.dart'; // ✅ added this

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const WaterFlowApp());
}

class WaterFlowApp extends StatelessWidget {
  const WaterFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Flow Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashWrapper(),
    );
  }
}

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  @override
  void initState() {
    super.initState();
    _startAfterSplash();
  }

  Future<void> _startAfterSplash() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    bool hasInternet = await _checkInternet();
    if (!hasInternet) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NoInternetScreen()),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  Future<bool> _checkInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

