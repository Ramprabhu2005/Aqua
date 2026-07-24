// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'login_screen.dart';
//
// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});
//
//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }
//
// class _OnboardingScreenState extends State<OnboardingScreen> {
//   int _currentIndex = 0;
//   final PageController _pageController = PageController();
//
//   final List<Map<String, String>> _pages = [
//     {
//       "image": "assets/images/monitor.png",
//       "title": "Monitor Flow",
//       "subtitle": "See water flow in real-time with accurate tracking."
//     },
//     {
//       "image": "assets/images/alert.png",
//       "title": "Get Alerts",
//       "subtitle": "Receive instant mobile notifications when flow is detected."
//     },
//     {
//       "image": "assets/images/history.png",
//       "title": "Track Usage",
//       "subtitle": "Check daily & weekly history of water consumption."
//     },
//   ];
//
//   //Save onboarding completion status
//   Future<void> _completeOnboarding() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('seenOnboarding', true);
//     if (mounted) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const LoginScreen()),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // 🔹 PageView
//           PageView.builder(
//             controller: _pageController,
//             itemCount: _pages.length,
//             onPageChanged: (index) {
//               setState(() => _currentIndex = index);
//             },
//             itemBuilder: (context, index) {
//               return _buildPage(
//                 _pages[index]["image"]!,
//                 _pages[index]["title"]!,
//                 _pages[index]["subtitle"]!,
//               );
//             },
//           ),
//
//           // 🔹 Skip button
//           Positioned(
//             top: 40,
//             right: 20,
//             child: TextButton(
//               onPressed: _completeOnboarding,
//               child: const Text(
//                 "Skip",
//                 style: TextStyle(fontSize: 16, color: Colors.blue),
//               ),
//             ),
//           ),
//
//           // 🔹 Page Indicator + Button
//           Positioned(
//             bottom: 40,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: List.generate(
//                     _pages.length,
//                         (index) => AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       width: _currentIndex == index ? 16 : 8,
//                       height: 8,
//                       decoration: BoxDecoration(
//                         color: _currentIndex == index
//                             ? Colors.blue
//                             : Colors.grey.shade400,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 if (_currentIndex == _pages.length - 1)
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       shape: const StadiumBorder(),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 40,
//                         vertical: 14,
//                       ),
//                     ),
//                     onPressed: _completeOnboarding,
//                     child: const Text(
//                       "Let's Flow",
//                       style: TextStyle(fontSize: 16, color: Colors.white),
//                     ),
//                   )
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPage(String image, String title, String subtitle) {
//     return Padding(
//       padding: const EdgeInsets.all(24.0),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Image.asset(image, height: 260),
//           const SizedBox(height: 30),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             subtitle,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontSize: 16, color: Colors.black87),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  Timer? _timer;

  final List<Map<String, String>> _pages = [
    {
      "image": "assets/images/monitor.png",
      "title": "Monitor Flow",
      "subtitle": "See water flow in real-time with accurate tracking."
    },
    {
      "image": "assets/images/alert.png",
      "title": "Get Alerts",
      "subtitle": "Receive instant mobile notifications when flow is detected."
    },
    {
      "image": "assets/images/history.png",
      "title": "Track Usage",
      "subtitle": "Check daily & weekly history of water consumption."
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentIndex < _pages.length - 1) {
        _currentIndex++;
        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      } else {
        _timer?.cancel(); // Stop auto-slide at last page
      }
    });
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return _buildPage(
                _pages[index]["image"]!,
                _pages[index]["title"]!,
                _pages[index]["subtitle"]!,
              );
            },
          ),

          // Skip Button
          Positioned(
            top: 50,
            right: 20,
            child: TextButton(
              onPressed: _completeOnboarding,
              child: const Text(
                "Skip",
                style: TextStyle(fontSize: 16, color: Colors.blue),
              ),
            ),
          ),

          // Page Indicator + Get Started Button
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                        (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: _currentIndex == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentIndex == index
                            ? Colors.blue
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                if (_currentIndex == _pages.length - 1)
                  GestureDetector(
                    onTap: _completeOnboarding,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Text(
                        "Let's Flow",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(String image, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            height: 260,
            child: Image.asset(image),
          ),
          const SizedBox(height: 40),
          Text(
            title,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          const SizedBox(height: 15),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
