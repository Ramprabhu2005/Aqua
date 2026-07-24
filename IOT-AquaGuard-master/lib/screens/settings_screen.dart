import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(bool)? onThemeChanged;

  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _unit = "Liters";
  bool _darkTheme = false;

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // clear login credentials
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _darkTheme ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.blue.shade400,
          title: const Text(
            "Settings",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
        ),
        backgroundColor: _darkTheme ? Colors.grey[850] : Colors.blue.shade50,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 🔹 User Profile Section
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: const Text("User Email"),
                subtitle: const Text("mathi@gmail.com"),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Notification Toggle
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: SwitchListTile(
                title: const Text("Enable Water Alerts"),
                subtitle: const Text("Receive notification when water is flowing"),
                value: _notificationsEnabled,
                onChanged: (val) => setState(() => _notificationsEnabled = val),
                secondary:
                const Icon(Icons.notifications_active, color: Colors.blue),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Units Selection
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.straighten, color: Colors.green),
                title: const Text("Units"),
                subtitle: Text(_unit),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Example unit selection
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => SizedBox(
                      height: 120,
                      child: Column(
                        children: [
                          ListTile(
                            title: const Text("Liters"),
                            onTap: () {
                              setState(() => _unit = "Liters");
                              Navigator.pop(context);
                            },
                          ),
                          ListTile(
                            title: const Text("Gallons"),
                            onTap: () {
                              setState(() => _unit = "Gallons");
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Theme Toggle
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: SwitchListTile(
                title: const Text("Dark Theme"),
                subtitle: const Text("Switch between light and dark mode"),
                value: _darkTheme,
                onChanged: (val) {
                  setState(() => _darkTheme = val);
                  if (widget.onThemeChanged != null) widget.onThemeChanged!(val);
                },
                secondary: const Icon(Icons.dark_mode, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 App Info
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.orange),
                title: const Text("About App"),
                subtitle: const Text("Version 1.0.0"),
              ),
            ),
            const SizedBox(height: 30),

            // 🔹 Logout Button (nicer style)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
              ),
              onPressed: () => _logout(context),
              child: const Text(
                "Logout",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
