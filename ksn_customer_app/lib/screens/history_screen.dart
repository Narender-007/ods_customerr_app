// ============================================================
// lib/screens/history_screen.dart — ICON IMPROVED VERSION
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'booking_details_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> bookings = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    setState(() {
      loading = true;
      error = null;
    });

    final prefs = await SharedPreferences.getInstance();

    final phone =
    (prefs.getString('user_phone') ?? '').replaceAll(' ', '').trim();

    if (phone.isEmpty) {
      setState(() {
        loading = false;
        error = "User not logged in";
      });
      return;
    }

    final result = await ApiService.getMyBookings(phone);

    setState(() => loading = false);

    if (result['success'] == true) {
      bookings = result['data'] ?? [];
    } else {
      error = result['error'];
    }

    setState(() {});
  }

  // ✅ STATUS UI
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

  // ✅ DATE FORMAT
  String getDate(String? iso) {
    if (iso == null) return '';
    try {
      final diff =
          DateTime.now().difference(DateTime.parse(iso)).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      return '$diff days ago';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text('My Bookings',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight:
                                FontWeight.w900)),
                        SizedBox(height: 4),
                        Text('Pull down to refresh',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh,
                          color: Colors.white),
                      onPressed: loadBookings,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 📦 BODY
          Expanded(
            child: loading
                ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFFF6B35)))
                : error != null
                ? Center(child: Text(error!))
                : bookings.isEmpty
                ? const Center(
                child: Text("No bookings found"))
                : RefreshIndicator(
              onRefresh: loadBookings,
              color:
              const Color(0xFFFF6B35),
              child: ListView.builder(
                padding:
                const EdgeInsets.all(16),
                itemCount: bookings.length,
                itemBuilder:
                    (context, index) {
                  final b = bookings[index];
                  final status = getStatus(
                      b['status']
                          ?.toString() ??
                          '');

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookingDetailsScreen(
                                bookingId:
                                b['id'],
                              ),
                        ),
                      );
                    },
                    child: Container(
                      margin:
                      const EdgeInsets.only(
                          bottom: 12),
                      padding:
                      const EdgeInsets.all(
                          16),
                      decoration:
                      BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius
                            .circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors
                                  .black
                                  .withOpacity(
                                  0.05),
                              blurRadius:
                              10)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          // 🛠️ SERVICE
                          Row(
                            children: [
                              const Text("🛠️",
                                  style:
                                  TextStyle(
                                      fontSize:
                                      18)),
                              const SizedBox(
                                  width: 8),
                              Expanded(
                                child: Text(
                                  "${b['service_category']} — ${b['service_type']}",
                                  style: const TextStyle(
                                      fontSize:
                                      15,
                                      fontWeight:
                                      FontWeight
                                          .w800),
                                ),
                              ),
                              Text(
                                getDate(b[
                                'created_at']
                                    ?.toString()),
                                style: const TextStyle(
                                    fontSize:
                                    12,
                                    color: Color(
                                        0xFF6B7280)),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height: 6),

                          // 📍 LOCATION
                          Row(
                            children: [
                              const Icon(
                                  Icons
                                      .location_on,
                                  size: 16,
                                  color: Color(
                                      0xFFFF6B35)),
                              const SizedBox(
                                  width: 6),
                              Expanded(
                                child: Text(
                                  b['location'] ??
                                      '',
                                  style: const TextStyle(
                                      fontSize:
                                      13,
                                      color: Color(
                                          0xFF6B7280)),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height: 10),

                          // 🔘 STATUS
                          Row(
                            children: [
                              const Icon(
                                  Icons
                                      .info_outline,
                                  size: 16),
                              const SizedBox(
                                  width: 6),
                              Container(
                                padding:
                                const EdgeInsets.symmetric(
                                    horizontal:
                                    12,
                                    vertical:
                                    5),
                                decoration:
                                BoxDecoration(
                                  color: status[
                                  'bg'],
                                  borderRadius:
                                  BorderRadius.circular(
                                      40),
                                ),
                                child: Text(
                                  status[
                                  'label'],
                                  style:
                                  TextStyle(
                                    fontSize:
                                    11,
                                    fontWeight:
                                    FontWeight
                                        .w800,
                                    color: status[
                                    'fg'],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height: 6),

                          // 🔢 REF ID
                          Row(
                            children: [
                              const Icon(
                                  Icons
                                      .confirmation_number,
                                  size: 14,
                                  color: Color(
                                      0xFF6B7280)),
                              const SizedBox(
                                  width: 6),
                              Text(
                                'Ref: KSN-${b['id']}',
                                style: const TextStyle(
                                    fontSize:
                                    11,
                                    color: Color(
                                        0xFF6B7280)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}