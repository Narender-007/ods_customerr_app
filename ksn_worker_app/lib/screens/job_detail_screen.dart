import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/service.dart';
import 'payment_screen.dart'; // ✅ for payment

class JobDetailScreen extends StatefulWidget {
  final Map<String, dynamic> job;
  final int workerId;
  final VoidCallback onUpdate;

  const JobDetailScreen({
    super.key,
    required this.job,
    required this.workerId,
    required this.onUpdate,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late String _status;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _status = widget.job['status']?.toString() ?? 'notified';
  }

  // ✅ CALL FUNCTION
  Future<void> _makeCall(String phone) async {
    final Uri url = Uri.parse("tel:$phone");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      _snack('Cannot make a call', isError: true);
    }
  }

  // ✅ UPDATED API FUNCTION
  Future<void> _updateStatus(String newStatus) async {
    setState(() => _loading = true);

    print("🔥 Worker ID: ${widget.workerId}");
    print("🔥 Booking ID: ${widget.job['id']}");
    print("🔥 Action: $newStatus");

    final result = await ApiService.updateBookingStatus(
      widget.workerId,
      widget.job['id'],
      newStatus,
    );

    setState(() {
      _loading = false;
      if (result['success'] == true) {
        _status = newStatus;
      }
    });

    if (!mounted) return;

    if (result['success'] == true) {
      widget.onUpdate();
      _snack('Status updated!', isError: false);
    } else {
      _snack(result['error'] ?? 'Update failed', isError: true);
    }
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
    ));
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w600))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E)))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Job Details',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Service banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text('Ref: KSN-${job['id']}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                          letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Text(
                      '${job['service_category']} — ${job['service_type']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2563EB))),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Customer details
            const Text('👤 Customer Details',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E))),

            const SizedBox(height: 12),

            _row('Name', job['user_name']?.toString() ?? ''),
            _row('Phone', job['phone']?.toString() ?? ''),
            _row('Area', job['location']?.toString() ?? ''),
            _row('Address', job['address']?.toString() ?? ''),

            if ((job['remarks']?.toString() ?? '').isNotEmpty)
              _row('Remarks', job['remarks'].toString()),

            const SizedBox(height: 20),

            // 🔹 CALL BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    _makeCall(job['phone']?.toString() ?? ''),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text('📞 Call: ${job['phone']}',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),

            const SizedBox(height: 10),

            // 🔹 CONTACT BUTTON
            if (_status == 'notified' || _status == 'pending') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () => _updateStatus('accepted'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : const Text('✅ Mark as Contacted',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
            ],

            // 🔹 COMPLETE BUTTON
            if (_status == 'contacted' || _status == 'accepted') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () async {
                    await _updateStatus('completed');

                    // 👉 OPEN PAYMENT SCREEN
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(
                          bookingId: job['id'],
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : const Text('🏁 Mark as Completed',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
            ],

            // 🔹 COMPLETED UI
            if (_status == 'completed')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                    child: Text('✅ Job Completed',
                        style: TextStyle(
                            color: Color(0xFF065F46),
                            fontWeight: FontWeight.w800,
                            fontSize: 16))),
              ),

            const SizedBox(height: 10),

            // 🔹 BACK BUTTON
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side:
                  const BorderSide(color: Color(0xFFE5E7EB), width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('← Back to Jobs',
                    style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}