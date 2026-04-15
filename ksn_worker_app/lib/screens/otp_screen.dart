// lib/screens/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/service.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _ctrl = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focus = List.generate(4, (_) => FocusNode());
  bool _loading = false;

  Future<void> _verify() async {
    final otp = _ctrl.map((c) => c.text).join();
    if (otp.length < 4) { _snack('Enter complete 4-digit OTP', isError: true); return; }

    setState(() => _loading = true);
    final result = await ApiService.verifyOtp(widget.phone, otp);
    setState(() => _loading = false);
    if (!mounted) return;

    if (result['success'] == true) {
      // Save worker session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('worker_id',    result['user_id'] ?? 0);
      await prefs.setString('worker_name',  result['name']  ?? '');
      await prefs.setString('worker_phone', result['phone'] ?? widget.phone);

      _snack('Login successful!', isError: false);

      // Check if profile is complete
      final workerId = result['user_id'] ?? 0;
      final profile  = await ApiService.getWorkerProfile(workerId);
      if (!mounted) return;

      final locations = profile['locations'] as List? ?? [];
      if (locations.isEmpty) {
        // New worker — go to register
        Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => RegisterScreen(workerId: workerId, phone: widget.phone)),
          (_) => false);
      } else {
        // Existing worker — go to home
        Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false);
      }
    } else {
      _snack(result['error'] ?? 'Invalid OTP', isError: true);
      for (final c in _ctrl) c.clear();
      _focus[0].requestFocus();
    }
  }

  Future<void> _resend() async {
    final result = await ApiService.sendOtp(widget.phone);
    if (!mounted) return;
    _snack(result['success'] == true ? 'OTP resent!' : result['error'] ?? 'Failed', isError: result['success'] != true);
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  void dispose() {
    for (final c in _ctrl)  c.dispose();
    for (final f in _focus) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        Container(
          color: const Color(0xFF2563EB),
          child: SafeArea(bottom: false, child: SizedBox(width: double.infinity,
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
          )),
        ),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 8),
            const Text('Enter OTP',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            const Text('Check your SMS for the 4-digit code',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
            const SizedBox(height: 36),

            // 4 OTP boxes
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (i) => SizedBox(
                width: 64, height: 72,
                child: TextFormField(
                  controller: _ctrl[i],
                  focusNode: _focus[i],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF2563EB)),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xFFEFF6FF),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF1D4ED8), width: 2.5)),
                  ),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 3) FocusScope.of(context).requestFocus(_focus[i + 1]);
                    if (v.isEmpty && i > 0)    FocusScope.of(context).requestFocus(_focus[i - 1]);
                    final full = _ctrl.map((c) => c.text).join();
                    if (full.length == 4) _verify();
                  },
                ),
              )),
            ),
            const SizedBox(height: 16),
            Center(child: TextButton(
              onPressed: _resend,
              child: const Text('Resend OTP',
                style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700)),
            )),
            const SizedBox(height: 24),

            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : _verify,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Verify & Continue →',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            )),
          ]),
        )),
      ]),
    );
  }
}
