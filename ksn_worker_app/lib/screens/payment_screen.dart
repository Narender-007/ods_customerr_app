import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/service.dart';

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

    // 🚨 VALIDATION ADDED
    if (_paymentType == 'online' && _imageFile == null) {
      _snack('Please upload payment screenshot', isError: true);
      return;
    }

    setState(() => _loading = true);

    print("💰 Payment Debug");
    print("Booking ID: ${widget.bookingId}");
    print("Type: $_paymentType");
    print("Image: ${_imageFile?.path}");

    final result = await ApiService.submitPayment(
      widget.bookingId,
      _paymentType,
      _imageFile?.path,
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      _snack('Payment updated successfully!', isError: false);
      Navigator.pop(context);
    } else {
      _snack(result['error'] ?? 'Payment failed', isError: true);
    }
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Payment',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        backgroundColor: const Color(0xFF2563EB),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 💳 PAYMENT TYPE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Payment Type',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),

                  RadioListTile(
                    value: 'cash',
                    groupValue: _paymentType,
                    onChanged: (val) => setState(() => _paymentType = val!),
                    title: const Text('Cash'),
                  ),

                  RadioListTile(
                    value: 'online',
                    groupValue: _paymentType,
                    onChanged: (val) => setState(() => _paymentType = val!),
                    title: const Text('Online'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📸 UPLOAD SCREENSHOT (ONLY FOR ONLINE)
            if (_paymentType == 'online')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Text('Upload Payment Screenshot',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),

                    const SizedBox(height: 10),

                    _imageFile == null
                        ? const Text('No file selected')
                        : Image.file(_imageFile!, height: 120),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: _pickImage,
                      child: const Text('📸 Pick Image'),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // ✅ SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(

                onPressed: (_loading || (_paymentType == 'online' && _imageFile == null))
                    ? null
                    : _submitPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit Payment',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}