// ============================================================
// KSN CONSULTING SERVICE — FIXED SNACKBAR VERSION ✅
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ✅ GLOBAL SNACKBAR KEY (FIX)
final GlobalKey<ScaffoldMessengerState> messengerKey =
GlobalKey<ScaffoldMessengerState>();

// COLORS
const kBrandOrange = Color(0xFFFF6B35);
const kBgGray = Color(0xFFF5F6FA);
const kTextDark = Color(0xFF1A1A2E);
const kTextMuted = Color(0xFF6B7280);

// BASE URL
const String kBaseUrl = 'http://172.31.34.110:8000';

void main() {
  runApp(const KSNApp());
}

class KSNApp extends StatelessWidget {
  const KSNApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey, // ✅ IMPORTANT FIX
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}

// ============================================================
// LOGIN SCREEN
// ============================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  // ✅ FIXED SNACKBAR METHOD
  void _showSnack(String msg, {bool isError = false}) {
    messengerKey.currentState?.clearSnackBars();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _sendOtp() async {
    print("BUTTON CLICKED 🔥");

    if (_phoneCtrl.text.trim().length < 10) {
      _showSnack('Enter valid phone number', isError: true);
      return;
    }

    setState(() => _loading = true);

    await Future.delayed(const Duration(seconds: 1)); // simulate API

    setState(() => _loading = false);

    _showSnack("OTP Sent Successfully ✅");

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpScreen(phone: _phoneCtrl.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgGray,
      body: Column(
        children: [
          // HEADER
          Container(
            color: kBrandOrange,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Text('📱', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text('Welcome!',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Enter your phone to continue',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // FORM
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      hintText: 'Enter phone number',
                    ),
                  ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      print("CLICKED 🔥");
                      _showSnack("NOW IT MUST WORK ✅");
                    },
                    child: Text("Test Snackbar"),
                  ),
                  // ElevatedButton(
                  //   onPressed: _loading ? null : _sendOtp,
                  //   child: _loading
                  //       ? const CircularProgressIndicator(color: Colors.white)
                  //       : const Text('Send OTP'),
                  // ),

                  const SizedBox(height: 20),

                  // ✅ TEST BUTTON
                  ElevatedButton(
                    onPressed: () {
                      _showSnack("Snackbar Working 🔥");
                    },
                    child: const Text("Test Snackbar"),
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

// ============================================================
// OTP SCREEN
// ============================================================

class OtpScreen extends StatelessWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  void _showSnack(String msg) {
    messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("OTP Screen")),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            _showSnack("OTP Verified ✅");
          },
          child: const Text("Verify OTP"),
        ),
      ),
    );
  }
}