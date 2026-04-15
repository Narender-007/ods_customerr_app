// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/service.dart';
import '../constants/constants.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  final int workerId;
  final String phone;
  const RegisterScreen({super.key, required this.workerId, required this.phone});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  int _step = 0;
  final Set<String> _locations = {};
  final Set<String> _services  = {};
  bool _loading = false;

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) { _snack('Enter your name');    return; }
    if (_locations.isEmpty)            { _snack('Select at least one location'); return; }
    if (_services.isEmpty)             { _snack('Select at least one service');  return; }

    setState(() => _loading = true);
    final result = await ApiService.updateWorker(
      workerId:  widget.workerId,
      name:      _nameCtrl.text.trim(),
      address:   _addressCtrl.text.trim(),
      locations: _locations.toList(),
      services:  _services.toList(),
    );
    setState(() => _loading = false);
    if (!mounted) return;

    if (result['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('worker_name', _nameCtrl.text.trim());
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    } else {
      _snack(result['error'] ?? 'Registration failed');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  void dispose() { _nameCtrl.dispose(); _addressCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Complete Your Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        backgroundColor: const Color(0xFF2563EB),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Column(children: [
        // Step progress bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: List.generate(4, (i) => Expanded(child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
            decoration: BoxDecoration(
              color: i <= _step ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(2),
            ),
          )))),
        ),

        // Step content
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: [_step0(), _step1(), _step2(), _step3()][_step],
        )),

        // Navigation buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            if (_step > 0) ...[
              SizedBox(width: double.infinity, child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2563EB), width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('← Back',
                  style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w800)),
              )),
              const SizedBox(height: 10),
            ],
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _loading ? null : () {
                if (_step < 3) setState(() => _step++);
                else _submit();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(_step < 3 ? 'Next →' : '✅ Complete Registration',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            )),
          ]),
        ),
      ]),
    );
  }

  // ── Step 0: Basic Info ───────────────────────────────────────
  Widget _step0() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('👤 Basic Info', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
    const SizedBox(height: 6),
    const Text('Tell us about yourself', style: TextStyle(color: Color(0xFF6B7280))),
    const SizedBox(height: 24),
    _label('Full Name *'),
    _field(_nameCtrl, 'Enter your full name'),
    _label('Address'),
    _field(_addressCtrl, 'Your home / work address', maxLines: 2),
  ]);

  // ── Step 1: Locations ────────────────────────────────────────
  Widget _step1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('📍 Service Locations', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
    const SizedBox(height: 6),
    const Text('Select all areas where you can work', style: TextStyle(color: Color(0xFF6B7280))),
    const SizedBox(height: 20),
    Wrap(spacing: 8, runSpacing: 8, children: kLocations.map((loc) {
      final sel = _locations.contains(loc);
      return GestureDetector(
        onTap: () => setState(() => sel ? _locations.remove(loc) : _locations.add(loc)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: sel ? const Color(0xFFEFF6FF) : Colors.white,
            border: Border.all(color: sel ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB), width: sel ? 2 : 1.5),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Text(loc, style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700,
            color: sel ? const Color(0xFF2563EB) : const Color(0xFF1A1A2E))),
        ),
      );
    }).toList()),
  ]);

  // ── Step 2: Services ─────────────────────────────────────────
  Widget _step2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('🔧 Your Services', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
    const SizedBox(height: 6),
    const Text('Select what you can fix or provide', style: TextStyle(color: Color(0xFF6B7280))),
    const SizedBox(height: 20),
    GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, childAspectRatio: 0.9,
        crossAxisSpacing: 10, mainAxisSpacing: 10,
      ),
      itemCount: kServices.length,
      itemBuilder: (ctx, i) {
        final svc = kServices[i];
        final sel = _services.contains(svc['name']);
        return GestureDetector(
          onTap: () => setState(() =>
            sel ? _services.remove(svc['name']) : _services.add(svc['name']!)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: sel ? const Color(0xFFEFF6FF) : Colors.white,
              border: Border.all(color: sel ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB), width: sel ? 2 : 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(svc['emoji']!, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              Text(svc['name']!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  color: sel ? const Color(0xFF2563EB) : const Color(0xFF1A1A2E))),
            ]),
          ),
        );
      },
    ),
  ]);

  // ── Step 3: ID Proof ─────────────────────────────────────────
  Widget _step3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('🪪 ID Proof', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
    const SizedBox(height: 6),
    const Text('Upload Aadhaar / PAN / Voter ID', style: TextStyle(color: Color(0xFF6B7280))),
    const SizedBox(height: 20),
    Container(
      width: double.infinity, height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 2, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('📁', style: TextStyle(fontSize: 40)),
        SizedBox(height: 12),
        Text('Tap to upload ID proof',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF6B7280))),
        SizedBox(height: 6),
        Text('JPG, PNG or PDF accepted',
          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
      ]),
    ),
    const SizedBox(height: 12),
    const Text('You can skip this now and upload later from Profile',
      style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
  ]);

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
  );

  Widget _field(TextEditingController ctrl, String hint, {int maxLines = 1}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF6B7280)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2)),
        ),
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
      ),
    );
}
