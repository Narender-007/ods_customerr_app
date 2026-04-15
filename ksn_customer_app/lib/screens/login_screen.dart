// ============================================================
// lib/screens/login_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading    = false;

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim().replaceAll(' ', '');

    if (phone.length < 10) {
      _showSnack('Enter a valid 10-digit phone number', isError: true);
      return;
    }

    setState(() => _loading = true);

    print('=============================');
    print('SENDING OTP');
    print('URL: ${ApiService.baseUrl}/auth/send-otp');
    print('Phone: +91$phone');
    print('=============================');

    final result = await ApiService.sendOtp('+91$phone');

    print('OTP Result: $result');

    setState(() => _loading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      _showSnack('OTP sent successfully!', isError: false);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(phone: '+91$phone'),
        ),
      );
    } else {
      _showSnack(result['error'] ?? 'Failed to send OTP', isError: true);
    }
  }

  // ── Test connection button handler ────────────────────────
  Future<void> _testConnection() async {
    print('=== TESTING CONNECTION ===');
    print('Base URL: ${ApiService.baseUrl}');

    _showSnack('Testing connection...', isError: false);

    final result = await ApiService.testConnection();

    print('Connection test result: $result');

    if (!mounted) return;

    if (result['success'] == true) {
      _showSnack('✅ Backend connected successfully!', isError: false);
    } else {
      _showSnack('❌ ${result['error']}', isError: true);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
        body: Builder(
            builder: (context) {
              return Column(
                children: [
                  // ── Orange header ─────────────────────────────────
                  Container(
                    color: const Color(0xFFFF6B35),
                    child: SafeArea(
                      bottom: false,
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(children: [
                          const SizedBox(height: 40),
                          const Text('📱', style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 16),
                          const Text('Welcome!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              )),
                          const SizedBox(height: 6),
                          Text('Enter your phone to continue',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 15,
                              )),
                          const SizedBox(height: 32),
                        ]),
                      ),
                    ),
                  ),

                  // ── Form ─────────────────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const Text('Enter Phone Number',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A2E),
                              )),
                          const SizedBox(height: 6),
                          const Text("We'll send you a one-time OTP via SMS",
                              style: TextStyle(fontSize: 14, color: Color(
                                  0xFF6B7280))),
                          const SizedBox(height: 24),

                          // ── Phone input row ───────────────────────
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                    color: const Color(0xFFE5E7EB), width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('🇮🇳 +91',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                decoration: InputDecoration(
                                  hintText: '98765 43210',
                                  counterText: '',
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB), width: 1.5),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB), width: 1.5),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFFF6B35), width: 2),
                                  ),
                                ),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 28),

                          // ── Send OTP button ───────────────────────
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _sendOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF6B35),
                                padding:
                                const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                                  : const Text('Send OTP →',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  )),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // ── TEST CONNECTION BUTTON (blue) ─────────
                          // DELETE THIS BUTTON AFTER TESTING
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _testConnection,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding:
                                const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: const Text(
                                '🔌 Test Backend Connection',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          // ── END TEST BUTTON ───────────────────────

                          const SizedBox(height: 16),

                          // ── Server URL indicator ──────────────────
                          // Shows which URL is being used — helpful for debugging
                          Center(
                            child: Text(
                              'Server: ${ApiService.baseUrl}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
        ),
    );
  }
}