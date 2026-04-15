// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/service.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim().replaceAll(' ', '');
    if (phone.length < 10) {
      _snack('Enter a valid 10-digit phone number', isError: true);
      return;
    }
    setState(() => _loading = true);

    print('Sending OTP to +91$phone');
    final result = await ApiService.sendOtp('+91$phone');
    print('Result: $result');

    setState(() => _loading = false);
    if (!mounted) return;

    if (result['success'] == true) {
      _snack('OTP sent successfully!', isError: false);
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => OtpScreen(phone: '+91$phone')));
    } else {
      _snack(result['error'] ?? 'Failed to send OTP', isError: true);
    }
  }

  Future<void> _testConnection() async {
    _snack('Testing connection...', isError: false);
    final result = await ApiService.testConnection();
    if (!mounted) return;
    if (result['success'] == true) {
      _snack('✅ Backend connected!', isError: false);
    } else {
      _snack('❌ ${result['error']}', isError: true);
    }
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  void dispose() { _phoneCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        // Blue header
        Container(
          color: const Color(0xFF2563EB),
          child: SafeArea(bottom: false, child: SizedBox(width: double.infinity,
            child: Column(children: [
              const SizedBox(height: 40),
              const Text('🔧', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              const Text('Service Partner Login',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Join KSN and get job alerts',
                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14)),
              const SizedBox(height: 32),
            ]),
          )),
        ),
        // Form
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 8),
            const Text('Enter Phone Number',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 6),
            const Text("We'll send you a one-time OTP via SMS",
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
            const SizedBox(height: 24),

            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🇮🇳 +91',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(child: TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: '98765 43210',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2)),
                ),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              )),
            ]),
            const SizedBox(height: 28),

            // Send OTP button
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : _sendOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Send OTP →',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            )),
            const SizedBox(height: 12),

            // Test connection button
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _testConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade300,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('🔌 Test Backend Connection',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
            )),
            const SizedBox(height: 12),
            Center(child: Text('Server: ${ApiService.baseUrl}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)))),
          ]),
        )),
      ]),
    );
  }
}
