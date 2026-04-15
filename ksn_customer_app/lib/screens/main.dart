// ============================================================
// lib/screens/profile_screen.dart — FULL FIXED VERSION
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'history_screen.dart';
import 'saved_address_screen.dart';
import 'notification_screen.dart';
import 'chatbot_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '';
  String _phone = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? 'Customer';
      _phone = prefs.getString('user_phone') ?? '';
      _loading = false;
    });
  }

  // ✅ LOGOUT
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
            (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // HEADER
          Container(
            color: const Color(0xFFFF6B35),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      child: Icon(Icons.person, size: 40),
                    ),
                    const SizedBox(height: 10),
                    Text(_name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    Text(_phone,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),

          // MENU
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _MenuItem(
                  label: 'My Bookingssssss33',
                  onTap: () {
                    print("CLICK BOOKINGS");
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => HistoryScreen()),
                    );
                  },
                ),

                _MenuItem(
                  label: 'Saved Addresses',
                  onTap: () {
                    print("CLICK ADDRESS");
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => SavedAddressScreen()),
                    );
                  },
                ),

                _MenuItem(
                  label: 'Notifications',
                  onTap: () {
                    print("CLICK NOTIFICATIONS");
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => NotificationScreen()),
                    );
                  },
                ),

                _MenuItem(
                  label: 'Contact Support',
                  onTap: () {
                    print("CLICK SUPPORT");
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ChatbotScreen()),
                    );
                  },
                ),

                _MenuItem(
                  label: 'Logout',
                  onTap: _logout,
                  isDanger: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MENU ITEM
// ============================================================

class _MenuItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  const _MenuItem({
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color:
                      isDanger ? Colors.red : Colors.black,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}