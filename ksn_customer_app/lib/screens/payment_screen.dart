// ============================================================
// lib/screens/payment_screen.dart — FULL FINAL VERSION
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import 'rating_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int bookingId;

  const PaymentScreen({super.key, required this.bookingId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _paymentType = 'cash'; // cash / online
  File? _imageFile;
  bool _loading = false;

  final ImagePicker _picker = ImagePicker();

  // 📸 PICK IMAGE
  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  // 💰 SUBMIT PAYMENT
  Future<void> _submitPayment() async {
    // ✅ VALIDATION
    if (_paymentType == 'online' && _imageFile == null) {
      _snack('Please upload payment screenshot', isError: true);
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.submitPayment(
      widget.bookingId,
      _paymentType,
      _imageFile?.path,
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      _snack('Payment successful!', isError: false);

      // 🔥 NAVIGATE TO RATING SCREEN
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RatingScreen(
            bookingId: widget.bookingId,
          ),
        ),
      );
    } else {
      _snack(result['error'] ?? 'Payment failed', isError: true);
    }
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // 🔷 HEADER (MATCH YOUR DESIGN)
      body: Column(
        children: [
          Container(
            color: const Color(0xFFFF6B35),
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Payment',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 🔷 BODY
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  // 💳 PAYMENT TYPE CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select Payment Type',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            fontFamily: 'Nunito',
                          ),
                        ),
                        const SizedBox(height: 10),

                        RadioListTile(
                          value: 'cash',
                          groupValue: _paymentType,
                          onChanged: (val) {
                            setState(() {
                              _paymentType = val!;
                              _imageFile = null; // reset image
                            });
                          },
                          title: const Text('Cash'),
                        ),

                        RadioListTile(
                          value: 'online',
                          groupValue: _paymentType,
                          onChanged: (val) {
                            setState(() {
                              _paymentType = val!;
                            });
                          },
                          title: const Text('Online'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📸 ONLINE IMAGE UPLOAD
                  if (_paymentType == 'online')
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Upload Payment Screenshot',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              fontFamily: 'Nunito',
                            ),
                          ),

                          const SizedBox(height: 10),

                          _imageFile == null
                              ? const Text('No file selected')
                              : ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              _imageFile!,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const SizedBox(height: 10),

                          ElevatedButton(
                            onPressed: _pickImage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B35),
                            ),
                            child: const Text(
                              '📸 Pick Image',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const Spacer(),

                  // ✅ SUBMIT BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submitPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding:
                        const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(
                          color: Colors.white)
                          : const Text(
                        'Submit Payment',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}