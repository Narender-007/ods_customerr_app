// ============================================================
// lib/screens/booking_form_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'confirm_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final String categoryName; // e.g. "AC"
  final String categoryEmoji; // e.g. "❄️"
  final String subType;      // e.g. "Installation"

  const BookingFormScreen({
    super.key,
    required this.categoryName,
    required this.categoryEmoji,
    required this.subType,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  String _selectedLocation = 'Kondapur, Hyderabad';
  bool   _loading          = false;

  static const List<String> _locations = [
    'Kondapur, Hyderabad',
    'Gachibowli, Hyderabad',
    'Madhapur, Hyderabad',
    'Banjara Hills, Hyderabad',
    'Kukatpally, Hyderabad',
    'Secunderabad, Hyderabad',
    'Ameerpet, Hyderabad',
    'Jubilee Hills, Hyderabad',
    'Begumpet, Hyderabad',
    'Dilsukhnagar, Hyderabad',
  ];

  // ── Submit booking ────────────────────────────────────────
  Future<void> _submitBooking() async {
    // Validate fields
    if (_nameCtrl.text.trim().isEmpty) {
      _showError('Please enter your name');
      return;
    }
    if (_phoneCtrl.text.trim().isEmpty) {
      _showError('Please enter your phone number');
      return;
    }
    if (_addressCtrl.text.trim().isEmpty) {
      _showError('Please enter your address');
      return;
    }

    setState(() => _loading = true);

    // ── Call API ─────────────────────────────────────────
    final result = await ApiService.createBooking(
      userName:        _nameCtrl.text.trim(),
      phone:           _phoneCtrl.text.trim(),
      location:        _selectedLocation,
      address:         _addressCtrl.text.trim(),
      serviceCategory: widget.categoryName,
      serviceType:     widget.subType,
      remarks:         _remarksCtrl.text.trim(),
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      // Go to confirmation screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmScreen(
            bookingId:       result['booking_id'].toString(),
            service:         '${widget.categoryName} — ${widget.subType}',
            location:        _selectedLocation,
            workersNotified: result['workers_notified'] ?? 0,
            message:         result['message'] ?? '',
          ),
        ),
      );
    } else {
      _showError(result['error'] ?? 'Booking failed. Please try again.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Service'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Service badge ───────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0EB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(widget.categoryEmoji,
                      style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.categoryName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFF6B35),
                        ),
                      ),
                      Text(
                        widget.subType,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Name ────────────────────────────────────
            _buildLabel('👤 Your Name *'),
            _buildTextField(
              controller: _nameCtrl,
              hint: 'Enter your full name',
            ),

            // ── Phone ───────────────────────────────────
            _buildLabel('📱 Phone Number *'),
            _buildTextField(
              controller: _phoneCtrl,
              hint: '+91 XXXXX XXXXX',
              type: TextInputType.phone,
            ),

            // ── Location dropdown ────────────────────────
            _buildLabel('📍 Select Area / Location'),
            DropdownButtonFormField<String>(
              value: _selectedLocation,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB), width: 1.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB), width: 1.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFFF6B35), width: 2)),
              ),
              items: _locations
                  .map((loc) =>
                      DropdownMenuItem(value: loc, child: Text(loc)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _selectedLocation = v!),
            ),
            const SizedBox(height: 16),

            // ── Map placeholder ─────────────────────────
            Container(
              width: double.infinity,
              height: 130,
              decoration: BoxDecoration(
                color: const Color(0xFF4DB6AC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('📍', style: TextStyle(fontSize: 40)),
                    SizedBox(height: 6),
                    Text(
                      'Tap to set exact location on map',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Address ─────────────────────────────────
            _buildLabel('🏠 Full Address *'),
            _buildTextField(
              controller: _addressCtrl,
              hint: 'Flat no, Building, Street...',
            ),

            // ── Remarks ─────────────────────────────────
            _buildLabel('📝 Remarks (optional)'),
            _buildTextField(
              controller: _remarksCtrl,
              hint: 'Describe the problem in detail...',
              maxLines: 3,
            ),

            const SizedBox(height: 8),

            // ── Submit button ────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  padding: const EdgeInsets.symmetric(vertical: 16),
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
                    : const Text(
                        '🚀 Submit Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Reusable widgets ───────────────────────────────────────

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF6B7280)),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFE5E7EB), width: 1.5)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFFF6B35), width: 2)),
        ),
      ),
    );
  }
}
