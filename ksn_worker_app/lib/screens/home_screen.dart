// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/service.dart';
import 'job_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabIndex == 0 ? const _JobsTab() : const ProfileScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: const Color(0xFF6B7280),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: const [
          BottomNavigationBarItem(icon: Text('💼', style: TextStyle(fontSize: 24)), label: 'Jobs'),
          BottomNavigationBarItem(icon: Text('👤', style: TextStyle(fontSize: 24)), label: 'Profile'),
        ],
      ),
    );
  }
}

// ── Jobs Tab ──────────────────────────────────────────────────
class _JobsTab extends StatefulWidget {
  const _JobsTab();
  @override
  State<_JobsTab> createState() => _JobsTabState();
}

class _JobsTabState extends State<_JobsTab> {
  List<dynamic> _jobs      = [];
  bool          _loading   = true;
  String?       _error;
  String        _name      = '';
  int           _workerId  = 0;
  bool          _isActive  = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });

    final prefs   = await SharedPreferences.getInstance();
    _workerId     = prefs.getInt('worker_id') ?? 0;
    _name         = prefs.getString('worker_name') ?? 'Partner';

    if (_workerId == 0) {
      setState(() { _loading = false; _error = 'Not logged in.'; });
      return;
    }

    // Load jobs and profile in parallel
    final results = await Future.wait([
      ApiService.getWorkerJobs(_workerId),
      ApiService.getWorkerProfile(_workerId),
    ]);

    final jobResult  = results[0];
    final profResult = results[1];

    if (jobResult['success'] == true) {
      final data = jobResult['data'];
      setState(() => _jobs = data is List ? data : []);
    } else {
      setState(() => _error = jobResult['error']);
    }

    if (profResult['success'] == true) {
      setState(() => _isActive = profResult['is_active'] ?? true);
    }

    setState(() => _loading = false);
  }

  Future<void> _toggleActive() async {
    final result = await ApiService.toggleAvailability(_workerId);
    if (result['success'] == true) {
      setState(() => _isActive = result['is_active'] ?? !_isActive);
      _snack(_isActive ? 'You are now Available' : 'You are now Offline', isError: false);
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'notified':  return '🔔 New Job';
      case 'contacted': return '📞 Contacted';
      case 'completed': return '✅ Completed';
      default:          return '⏳ Pending';
    }
  }

  Color _statusBg(String? status) {
    switch (status) {
      case 'contacted': return const Color(0xFFDBEAFE);
      case 'completed': return const Color(0xFFD1FAE5);
      default:          return const Color(0xFFFEF3C7);
    }
  }

  Color _statusFg(String? status) {
    switch (status) {
      case 'contacted': return const Color(0xFF1E40AF);
      case 'completed': return const Color(0xFF065F46);
      default:          return const Color(0xFF92400E);
    }
  }

  String _date(String? iso) {
    if (iso == null) return '';
    try {
      final d = DateTime.now().difference(DateTime.parse(iso)).inDays;
      if (d == 0) return 'Today';
      if (d == 1) return 'Yesterday';
      return '$d days ago';
    } catch (_) { return ''; }
  }

  String _emoji(String? cat) {
    const map = {
      'AC': '❄️', 'Fridge': '🧊', 'TV': '📺',
      'Plumbing': '🔧', 'Electrician': '⚡',
      'Geyser': '🚿', 'Cleaning': '🧹',
      'Beautician': '💅', 'Saloon': '💈',
    };
    return map[cat] ?? '🛠️';
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
      duration: const Duration(seconds: 2),
    ));
  }

  int get _total     => _jobs.length;
  int get _completed => _jobs.where((j) => j['status'] == 'completed').length;
  int get _newJobs   => _jobs.where((j) => j['status'] == 'notified').length;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF2563EB),
      child: CustomScrollView(slivers: [
        // Header
        SliverToBoxAdapter(child: Container(
          color: const Color(0xFF2563EB),
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hello, $_name 👋',
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                const Text('Incoming Jobs',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              ]),
              // Availability toggle
              GestureDetector(
                onTap: _toggleActive,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: _isActive ? const Color(0xFF16A34A) : const Color(0xFF6B7280),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(_isActive ? 'Available' : 'Offline',
                      style: TextStyle(
                        color: _isActive ? const Color(0xFF16A34A) : const Color(0xFF6B7280),
                        fontSize: 12, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            // Stats row
            Row(children: [
              _statCard('💼 Total', '$_total'),
              const SizedBox(width: 10),
              _statCard('✅ Done', '$_completed'),
              const SizedBox(width: 10),
              _statCard('🔔 New', '$_newJobs'),
            ]),
          ]),
        )),

        // Body
        if (_loading)
          const SliverFillRemaining(child: Center(
            child: CircularProgressIndicator(color: Color(0xFF2563EB))))
        else if (_error != null)
          SliverFillRemaining(child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('❌', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
                child: const Text('Try Again', style: TextStyle(color: Colors.white))),
            ],
          )))
        else if (_jobs.isEmpty)
          SliverFillRemaining(child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📭', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text('No jobs yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('New jobs in your area will appear here',
                style: TextStyle(color: Color(0xFF6B7280))),
              const SizedBox(height: 16),
              TextButton(onPressed: _load,
                child: const Text('Refresh', style: TextStyle(color: Color(0xFF2563EB)))),
            ],
          )))
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                final job    = _jobs[i];
                final status = job['status']?.toString();
                return GestureDetector(
                  onTap: () => Navigator.push(ctx, MaterialPageRoute(
                    builder: (_) => JobDetailScreen(job: job, workerId: _workerId, onUpdate: _load))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)],
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(_emoji(job['service_category']?.toString()),
                          style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${job['service_category']} — ${job['service_type']}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E))),
                          Text(job['location']?.toString() ?? '',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                        ])),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusBg(status),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Text(_statusLabel(status),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
                              color: _statusFg(status))),
                        ),
                      ]),
                      const Divider(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('👤 ${job['user_name'] ?? ''}',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                        Text(_date(job['created_at']?.toString()),
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                      ]),
                      if ((job['remarks']?.toString() ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F6FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('"${job['remarks']}"',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280),
                              fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ]),
                  ),
                );
              },
              childCount: _jobs.length,
            )),
          ),
      ]),
    );
  }

  Widget _statCard(String label, String value) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 10, fontWeight: FontWeight.w700),
        textAlign: TextAlign.center),
    ]),
  ));
}
