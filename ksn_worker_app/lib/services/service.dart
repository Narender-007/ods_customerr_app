// ============================================================
// lib/services/service.dart — Worker App API Service
// ============================================================

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // ── YOUR SERVER IP ────────────────────────────────────────
  static const String baseUrl = 'http://172.31.34.90:8000';

  static const Duration _timeout = Duration(seconds: 10);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ══════════════════════════════════════════════════════════
  // CORE REQUESTS
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    try {
      print('POST $baseUrl$path body: ${jsonEncode(body)}');
      final res = await http
          .post(Uri.parse('$baseUrl$path'),
          headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
      print('Response ${res.statusCode}: ${res.body}');
      final data = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (data is Map<String, dynamic>) return {'success': true, ...data};
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': (data is Map ? data['detail'] : 'Error').toString()};
    } on SocketException {
      return {'success': false, 'error': 'Cannot connect to server.\nCheck WiFi and server IP.'};
    } catch (e) {
      return {'success': false, 'error': 'Connection timed out.'};
    }
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    try {
      print('GET $baseUrl$path');
      final res = await http
          .get(Uri.parse('$baseUrl$path'), headers: _headers)
          .timeout(_timeout);
      print('Response ${res.statusCode}: ${res.body}');
      final data = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (data is List) return {'success': true, 'data': data};
        if (data is Map<String, dynamic>) return {'success': true, ...data};
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': (data is Map ? data['detail'] : 'Error').toString()};
    } on SocketException {
      return {'success': false, 'error': 'Cannot connect to server.'};
    } catch (e) {
      return {'success': false, 'error': 'Connection timed out.'};
    }
  }

  static Future<Map<String, dynamic>> _put(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .put(Uri.parse('$baseUrl$path'),
          headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (data is Map<String, dynamic>) return {'success': true, ...data};
        return {'success': true};
      }
      return {'success': false, 'error': (data is Map ? data['detail'] : 'Error').toString()};
    } on SocketException {
      return {'success': false, 'error': 'Cannot connect to server.'};
    } catch (e) {
      return {'success': false, 'error': 'Connection timed out.'};
    }
  }

  static Future<Map<String, dynamic>> _patch(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .patch(Uri.parse('$baseUrl$path'),
          headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (data is Map<String, dynamic>) return {'success': true, ...data};
        return {'success': true};
      }
      return {'success': false, 'error': (data is Map ? data['detail'] : 'Error').toString()};
    } on SocketException {
      return {'success': false, 'error': 'Cannot connect to server.'};
    } catch (e) {
      return {'success': false, 'error': 'Connection timed out.'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // AUTH
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> sendOtp(String phone) =>
      _post('/auth/send-otp', {'phone': phone, 'role': 'worker'});

  static Future<Map<String, dynamic>> verifyOtp(
      String phone, String otpCode) =>
      _post('/auth/verify-otp',
          {'phone': phone, 'otp_code': otpCode, 'role': 'worker'});

  // ══════════════════════════════════════════════════════════
  // WORKER PROFILE
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> getWorkerProfile(int workerId) =>
      _get('/workers/$workerId');

  static Future<Map<String, dynamic>> getWorkerByPhone(String phone) =>
      _get('/workers/by-phone/$phone');

  static Future<Map<String, dynamic>> updateWorker({
    required int workerId,
    String? name,
    String? address,
    List<String>? locations,
    List<String>? services,
    bool? isActive,
  }) {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (address != null) body['address'] = address;
    if (locations != null) body['locations'] = locations;
    if (services != null) body['services'] = services;
    if (isActive != null) body['is_active'] = isActive;
    return _put('/workers/$workerId', body);
  }

  static Future<Map<String, dynamic>> toggleAvailability(int workerId) =>
      _get('/workers/$workerId/toggle-active');

  // ══════════════════════════════════════════════════════════
  // WORKER JOBS
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> getWorkerJobs(int workerId) =>
      _get('/bookings/worker/$workerId');

  // ✅ UPDATED BOOKING ACTION (IMPORTANT CHANGE)
  static Future<Map<String, dynamic>> updateBookingStatus(
      int workerId, int bookingId, String action) {
    return _post(
      '/bookings/worker/$bookingId/action/$workerId',
      {'action': action},
    );
  }

  // ══════════════════════════════════════════════════════════
  // PAYMENT
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> updatePayment({
    required int bookingId,
    required String paymentType,
    String paymentProof = "",
  }) {
    return _post('/bookings/$bookingId/payment', {
      'payment_type': paymentType,
      'payment_proof': paymentProof,
    });
  }

  // ══════════════════════════════════════════════════════════
  // COMPLETE JOB
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> completeJob(
      int workerId, int bookingId) {
    return _post('/bookings/worker/$workerId/complete', {});
  }

  // ══════════════════════════════════════════════════════════
  // RATING
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> submitRating({
    required int bookingId,
    required int workerId,
    required int rating,
    String review = "",
  }) {
    return _post('/bookings/$bookingId/rating/$workerId', {
      'rating': rating,
      'review': review,
    });
  }


  static Future<Map<String, dynamic>> submitPayment(
      int bookingId, String paymentType, String? filePath) async {

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/bookings/$bookingId/payment'),
      );

      request.fields['payment_type'] = paymentType;

      if (filePath != null) {
        request.files.add(
          await http.MultipartFile.fromPath('payment_proof', filePath),
        );
      }

      final streamed = await request.send();
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return {'success': true, ...data};
      }

      return {'success': false, 'error': data['detail'] ?? 'Payment failed'};
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // CONNECTION TEST
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> testConnection() => _get('/');
}
