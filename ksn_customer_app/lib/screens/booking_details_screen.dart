// ============================================================
// lib/screens/booking_details_screen.dart — ICON IMPROVED UI
// ============================================================

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'payment_screen.dart';

class BookingDetailsScreen extends StatefulWidget {
  final int bookingId;

  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  Map<String, dynamic>? booking;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final res = await ApiService.getBookingDetails(widget.bookingId);

    if (res['success']) {
      setState(() {
        booking = res['data'];
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Map getStatus(String status) {
    switch (status) {
      case 'notified':
        return {
          "bg": const Color(0xFFFEF3C7),
          "fg": const Color(0xFF92400E),
          "label": '🔔 Worker Notified'
        };
      case 'contacted':
        return {
          "bg": const Color(0xFFD1FAE5),
          "fg": const Color(0xFF065F46),
          "label": '📞 Worker Contacted'
        };
      case 'completed':
        return {
          "bg": const Color(0xFFDBEAFE),
          "fg": const Color(0xFF1E40AF),
          "label": '✅ Completed'
        };
      default:
        return {
          "bg": const Color(0xFFFEF3C7),
          "fg": const Color(0xFF92400E),
          "label": '⏳ Finding Worker'
        };
    }
  }

  // ✅ REUSABLE ROW WITH ICON
  Widget _rowItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFFFF6B35)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6FA),
        body: Center(
          child: CircularProgressIndicator(
              color: Color(0xFFFF6B35)),
        ),
      );
    }

    if (booking == null) {
      return const Scaffold(
        body: Center(child: Text("Booking not found")),
      );
    }

    final isPaid = booking!['payment_status'] == 'paid';
    final status = getStatus(booking!['status'] ?? '');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: Column(
        children: [
          // 🔥 HEADER
          Container(
            color: const Color(0xFFFF6B35),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Booking Details",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🧾 SERVICE CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black
                                .withOpacity(0.05),
                            blurRadius: 10)
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text("🛠️",
                                style:
                                TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "${booking!['service_category']} — ${booking!['service_type']}",
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.w800),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        _rowItem(Icons.location_on,
                            "Location", booking!['location'] ?? ""),

                        _rowItem(Icons.confirmation_number,
                            "Booking ID", "KSN-${booking!['id']}"),

                        const SizedBox(height: 10),

                        // STATUS BADGE
                        Row(
                          children: [
                            const Icon(Icons.info_outline,
                                size: 18),
                            const SizedBox(width: 8),
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6),
                              decoration: BoxDecoration(
                                color: status['bg'],
                                borderRadius:
                                BorderRadius.circular(
                                    40),
                              ),
                              child: Text(
                                status['label'],
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.w800,
                                  fontSize: 12,
                                  color: status['fg'],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 💳 PAYMENT CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.payment,
                                color: Color(0xFFFF6B35)),
                            SizedBox(width: 8),
                            Text("Payment Info",
                                style: TextStyle(
                                    fontWeight:
                                    FontWeight.w800,
                                    fontSize: 16)),
                          ],
                        ),

                        const SizedBox(height: 12),

                        _rowItem(
                          Icons.check_circle,
                          "Status",
                          booking!['payment_status'] ??
                              'pending',
                        ),

                        _rowItem(
                          Icons.account_balance_wallet,
                          "Type",
                          booking!['payment_type'] ?? '-',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ✅ PAY BUTTON
          if (!isPaid)
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.payment,
                      color: Colors.white),
                  label: const Text("Pay Now"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentScreen(
                          bookingId: booking!['id'],
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    const Color(0xFFFF6B35),
                    padding:
                    const EdgeInsets.symmetric(
                        vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}