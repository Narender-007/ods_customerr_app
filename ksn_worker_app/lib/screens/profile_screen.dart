// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/service.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> _profile = {};
  bool _loading = true;
  int  _workerId = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    _workerId = prefs.getInt('worker_id') ?? 0;

    if (_workerId > 0) {
      final result = await ApiService.getWorkerProfile(_workerId);
      if (result['success'] == true) setState(() => _profile = result);
    }
    setState(() => _loading = false);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout')),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)));

    final locations = (_profile['locations'] as List?) ?? [];
    final services  = (_profile['services']  as List?) ?? [];
    final verified  = _profile['is_verified'] == true;
    final idUploaded = _profile['id_proof_uploaded'] == true;

    return SingleChildScrollView(
      child: Column(children: [
        // Header
        Container(
          color: const Color(0xFF2563EB),
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 28),
          child: Column(children: [
            Container(
              width: 76, height: 76,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
              ),
              child: const Center(child: Text('🔧', style: TextStyle(fontSize: 36))),
            ),
            const SizedBox(height: 12),
            Text(_profile['name']?.toString() ?? 'Worker',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(_profile['phone']?.toString() ?? '',
              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: verified
                  ? Colors.white.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.3),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                verified ? '✅ Verified Partner' : '⏳ Pending Verification',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Locations
            const Text('📍 My Service Areas',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 10),
            locations.isEmpty
              ? const Text('No locations added', style: TextStyle(color: Color(0xFF6B7280)))
              : Wrap(spacing: 8, runSpacing: 8, children: locations.map((loc) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(loc.toString(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
                )).toList()),
            const SizedBox(height: 20),

            // Services
            const Text('🔧 My Services',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 10),
            services.isEmpty
              ? const Text('No services added', style: TextStyle(color: Color(0xFF6B7280)))
              : Wrap(spacing: 8, runSpacing: 8, children: services.map((svc) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(svc.toString(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
                )).toList()),
            const SizedBox(height: 20),

            // ID Proof status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: idUploaded ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                Text(idUploaded ? '✅' : '⚠️', style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(idUploaded ? 'ID Proof Uploaded' : 'ID Proof Not Uploaded',
                    style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800,
                      color: idUploaded ? const Color(0xFF065F46) : const Color(0xFF92400E))),
                  Text(idUploaded ? 'Under review by admin' : 'Upload to get verified',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                ])),
              ]),
            ),
            const SizedBox(height: 20),

            // Menu items
            _MenuItem(emoji: '✏️', label: 'Edit Profile & Services', onTap: () =>
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => RegisterScreen(workerId: _workerId, phone: _profile['phone']?.toString() ?? '')))),
            _MenuItem(emoji: '🔔', label: 'Notification Settings', onTap: () {}),
            _MenuItem(emoji: '📞', label: 'Contact KSN Support',   onTap: () {}),
            _MenuItem(emoji: '🚪', label: 'Logout', onTap: _logout, isDanger: true),
          ]),
        ),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String emoji, label;
  final VoidCallback onTap;
  final bool isDanger;
  const _MenuItem({required this.emoji, required this.label, required this.onTap, this.isDanger = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
            color: isDanger ? Colors.red : const Color(0xFF1A1A2E)))),
        Icon(Icons.chevron_right, color: isDanger ? Colors.red : const Color(0xFF6B7280)),
      ]),
    ),
  );
}
