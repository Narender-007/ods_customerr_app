import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class GetProfileScreen extends StatefulWidget {
  const GetProfileScreen({super.key});

  @override
  State<GetProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<GetProfileScreen> {
  String name = '';
  String phone = '';
  String address = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ✅ LOAD PROFILE
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    phone = (prefs.getString('user_phone') ?? '')
        .replaceAll(' ', '')
        .trim();

    final res = await ApiService.getProfile(phone);

    if (res['success']) {
      setState(() {
        name = res['data']['name'] ?? 'Customer';
        address = res['data']['address'] ?? 'No address added';
        loading = false;
      });
    } else {
      loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Column(
        children: [
          // ───────── HEADER ─────────
          Container(
            width: double.infinity,
            color: const Color(0xFFFF6B35),
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
            child: Column(
              children: [
                // PROFILE ICON
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person,
                      size: 42, color: Colors.grey),
                ),

                const SizedBox(height: 12),

                // NAME
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // PHONE (READ ONLY)
                Text(
                  phone,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // ───────── DETAILS ─────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ADDRESS CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Color(0xFFFF6B35)),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            address,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}