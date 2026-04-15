// ============================================================
// lib/screens/otp_screen.dart — COMPLETE FIXED VERSION
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
  List.generate(4, (_) => FocusNode());
  bool _loading = false;

  Future<void> _verifyOtp() async {
    final otp = _controllers.map((c) => c.text).join();

    if (otp.length < 4) {
      _showSnack('Please enter the complete 4-digit OTP', isError: true);
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.verifyOtp(
      phone:   widget.phone,
      otpCode: otp,
      role:    'customer',
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      // ── Save ALL user info to device ───────────────────
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id',      result['user_id'] ?? 0);
      await prefs.setString('user_name',  result['name']   ?? '');
      await prefs.setString('user_phone', result['phone']  ?? widget.phone);
      await prefs.setString('user_role',  result['role']   ?? 'customer');

      if (!mounted) return;
      _showSnack('Login successful!', isError: false);

      // Go to home, remove all previous screens
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (_) => false,
      );
    } else {
      _showSnack(result['error'] ?? 'Invalid OTP. Please try again.', isError: true);
      // Clear boxes
      for (final c in _controllers) c.clear();
      _focusNodes[0].requestFocus();
    }
  }

  Future<void> _resendOtp() async {
    _showSnack('Sending OTP...', isError: false);
    final result = await ApiService.sendOtp(widget.phone);
    if (!mounted) return;
    if (result['success'] == true) {
      _showSnack('OTP resent successfully!', isError: false);
    } else {
      _showSnack(result['error'] ?? 'Could not resend OTP', isError: true);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes)  f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        // Orange header
        Container(
          color: const Color(0xFFFF6B35),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              width: double.infinity,
              child: Column(children: [
                const SizedBox(height: 40),
                const Text('🔐', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                const Text('Verify OTP',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('Code sent to ${widget.phone}',
                    style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15)),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ),

        // OTP entry
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text('Enter OTP',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
                const SizedBox(height: 8),
                const Text('Check your SMS for the 4-digit code',
                    style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                const SizedBox(height: 36),

                // 4 OTP boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (i) {
                    return SizedBox(
                      width: 64, height: 72,
                      child: TextFormField(
                        controller: _controllers[i],
                        focusNode:  _focusNodes[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFFFF6B35)),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0xFFFFF0EB),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFFF6B35), width: 2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE55A25), width: 2.5),
                          ),
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && i < 3) {
                            FocusScope.of(context).requestFocus(_focusNodes[i + 1]);
                          }
                          if (value.isEmpty && i > 0) {
                            FocusScope.of(context).requestFocus(_focusNodes[i - 1]);
                          }
                          // Auto verify when all 4 digits entered
                          final full = _controllers.map((c) => c.text).join();
                          if (full.length == 4) _verifyOtp();
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // Resend
                Center(
                  child: TextButton(
                    onPressed: _resendOtp,
                    child: const Text('Resend OTP',
                        style: TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 24),

                // Verify button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _loading
                        ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Verify & Continue →',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
