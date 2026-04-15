// ============================================================
// lib/services/api_service.dart — COMPLETE FIXED VERSION
// ============================================================

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // ── YOUR SERVER IP ────────────────────────────────────────
  // Change this to your Mac WiFi IP
  static const String baseUrl = 'http://172.31.34.110:8000';

  static const Duration _timeout = Duration(seconds: 10);

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept':       'application/json',
  };

  // ══════════════════════════════════════════════════════════
  // CORE REQUEST METHODS
  // ══════════════════════════════════════════════════════════

  static Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    try {
      print('POST $baseUrl$path');
      print('Body: ${jsonEncode(body)}');

      final response = await http
          .post(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      print('Response ${response.statusCode}: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded is Map<String, dynamic>) {
          return {'success': true, ...decoded};
        }
        return {'success': true, 'data': decoded};
      } else {
        final detail = decoded is Map ? decoded['detail'] : 'Server error';
        return {'success': false, 'error': detail.toString()};
      }
    } on SocketException catch (e) {
      print('SocketException: $e');
      return {
        'success': false,
        'error':
        'Cannot connect to server.\nCheck that FastAPI is running at $baseUrl'
      };
    } on TimeoutException {
      return {'success': false, 'error': 'Request timed out. Server not responding.'};
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'error': 'Unexpected error: $e'};
    }
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    try {
      print('GET $baseUrl$path');

      final response = await http
          .get(Uri.parse('$baseUrl$path'), headers: _headers)
          .timeout(_timeout);

      print('Response ${response.statusCode}: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // ── Handle LIST response (e.g. bookings list) ──────
        if (decoded is List) {
          return {'success': true, 'data': decoded};
        }
        // ── Handle MAP response ────────────────────────────
        if (decoded is Map<String, dynamic>) {
          return {'success': true, ...decoded};
        }
        return {'success': true, 'data': decoded};
      } else {
        final detail = decoded is Map ? decoded['detail'] : 'Server error';
        return {'success': false, 'error': detail.toString()};
      }
    } on SocketException catch (e) {
      print('SocketException: $e');
      return {
        'success': false,
        'error':
        'Cannot connect to server.\nCheck that FastAPI is running at $baseUrl'
      };
    } on TimeoutException {
      return {'success': false, 'error': 'Request timed out.'};
    } catch (e) {
      print('Error: $e');
      return {'success': false, 'error': 'Unexpected error: $e'};
    }
  }

  static Future<Map<String, dynamic>> _patch(
      String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .patch(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      final decoded = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, ...decoded};
      }
      return {'success': false, 'error': decoded['detail'] ?? 'Update failed'};
    } catch (e) {
      return {'success': false, 'error': 'Cannot connect to server.'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // AUTH
  // ══════════════════════════════════════════════════════════

  /// Send OTP to phone number via Twilio SMS
  static Future<Map<String, dynamic>> sendOtp(
      String phone, {
        String role = 'customer',
      }) async {
    print('=============================');
    print('SENDING OTP');
    print('URL: $baseUrl/auth/send-otp');
    print('Phone: $phone');
    print('=============================');

    final result = await _post('/auth/send-otp', {
      'phone': phone,
      'role':  role,
    });

    print('OTP Result: $result');
    return result;
  }

  /// Verify OTP — returns user info on success
  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otpCode,
    String name = '',
    String role = 'customer',
  }) async {
    return _post('/auth/verify-otp', {
      'phone':    phone,
      'otp_code': otpCode,
      'name':     name,
      'role':     role,
    });
  }

  // ══════════════════════════════════════════════════════════
  // BOOKINGS
  // ══════════════════════════════════════════════════════════

  /// Create booking + sends Twilio SMS to matched workers
  static Future<Map<String, dynamic>> createBooking({
    required String userName,
    required String phone,
    required String location,
    required String address,
    required String serviceCategory,
    required String serviceType,
    String remarks = '',
  }) async {
    return _post('/bookings/', {
      'user_name':        userName,
      'phone':            phone,
      'location':         location,
      'address':          address,
      'service_category': serviceCategory,
      'service_type':     serviceType,
      'remarks':          remarks,
    });
  }

  /// Get all bookings for a customer by phone number
  /// FastAPI returns a plain LIST [] for this endpoint
  static Future<Map<String, dynamic>> getMyBookings(String phone) async {
    try {
      final url = '$baseUrl/bookings/user/$phone';
      print('GET $url');

      final response = await http
          .get(Uri.parse(url), headers: _headers)
          .timeout(_timeout);

      print('Bookings response ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // This endpoint returns a plain list
        if (decoded is List) {
          return {'success': true, 'data': decoded};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'error': 'Failed to load bookings (${response.statusCode})'
        };
      }
    } on SocketException {
      return {'success': false, 'error': 'Cannot connect to server.'};
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Get single booking by ID
  static Future<Map<String, dynamic>> getBooking(int bookingId) async {
    return _get('/bookings/$bookingId');
  }

  /// Update booking status
  static Future<Map<String, dynamic>> updateBookingStatus(
      int bookingId, String status) async {
    return _patch('/bookings/$bookingId/status', {'status': status});
  }

  // ══════════════════════════════════════════════════════════
  // WORKERS
  // ══════════════════════════════════════════════════════════

  /// Get worker profile by ID
  static Future<Map<String, dynamic>> getWorkerProfile(int workerId) async {
    return _get('/workers/$workerId');
  }

  /// Get worker jobs
  static Future<Map<String, dynamic>> getWorkerJobs(int workerId) async {
    return _get('/bookings/worker/$workerId');
  }

  /// Toggle worker availability
  static Future<Map<String, dynamic>> toggleAvailability(int workerId) async {
    return _get('/workers/$workerId/toggle-active');
  }

  // ─────────────────────────────────────────
// ✅ GET SINGLE BOOKING DETAILS
// ─────────────────────────────────────────
  static Future<Map<String, dynamic>> getBookingDetails(int bookingId) async {
    try {
      print("📡 GET BOOKING DETAILS: $bookingId");

      final res = await http.get(
        Uri.parse('$baseUrl/bookings/$bookingId'),
      );

      print("STATUS: ${res.statusCode}");
      print("BODY: ${res.body}");

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {"success": true, "data": data};
      }

      return {"success": false, "error": data['detail'] ?? "Error"};
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ─────────────────────────────────────────
  // ✅ PAYMENT (MULTIPART)
  // ─────────────────────────────────────────
  static Future<Map<String, dynamic>> submitPayment(
      int bookingId,
      String paymentType,
      String? filePath,
      ) async {
    try {
      print("💰 PAYMENT API HIT");

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/bookings/$bookingId/payment'),
      );

      request.fields['payment_type'] = paymentType;

      // 📸 optional image
      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'payment_proof',
            filePath,
          ),
        );
      }

      final response = await request.send();
      final res = await http.Response.fromStream(response);

      print("STATUS: ${res.statusCode}");
      print("BODY: ${res.body}");

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {"success": true, ...data};
      }

      return {"success": false, "error": data['detail'] ?? "Payment failed"};
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ─────────────────────────────────────────
  // ✅ COMPLETE JOB (WORKER SIDE)
  // ─────────────────────────────────────────
  static Future<Map<String, dynamic>> completeJob(int bookingId) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/bookings/worker/$bookingId/complete'),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {"success": true};
      }

      return {"success": false, "error": data['detail']};
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ─────────────────────────────────────────
  // ✅ SUBMIT RATING
  // ─────────────────────────────────────────
  static Future<Map<String, dynamic>> submitRating({
    required int bookingId,
    required int workerId,
    required int rating,
    String review = "",
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/bookings/$bookingId/rating/$workerId'),
        body: jsonEncode({
          "rating": rating,
          "review": review,
        }),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {"success": true};
      }

      return {"success": false, "error": data['detail']};
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ✅ GET PROFILE
  static Future<Map<String, dynamic>> getProfile(String phone) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/auth/customer/$phone'),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {"success": true, "data": data};
      }

      return {"success": false, "error": data['detail']};
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

// ✅ UPDATE PROFILE
  static Future<Map<String, dynamic>> updateProfile(
      String phone, String name, String address) async {

    final res = await http.put(
      Uri.parse('$baseUrl/customer/$phone'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "address": address,
      }),
    );

    return {"success": res.statusCode == 200};
  }

  // ══════════════════════════════════════════════════════════
  // CONNECTION TEST
  // ══════════════════════════════════════════════════════════

  /// Test if server is reachable
  static Future<Map<String, dynamic>> testConnection() async {
    return _get('/');
  }
}

// ignore: avoid_catching_errors
class TimeoutException implements Exception {
  const TimeoutException();
}


// // ============================================================
// // lib/services/api_service.dart
// // Complete API connection to FastAPI backend
// // ============================================================
//
// import 'dart:convert';
// import 'dart:io';
// import 'package:http/http.dart' as http;
//
// class ApiService {
//   // ─── IMPORTANT: IP ADDRESS RULES ───────────────────────────
//   // Android Emulator  → use 10.0.2.2  (NOT localhost, NOT 127.0.0.1)
//   // Real Android Phone → use your PC's WiFi IP e.g. 192.168.1.5
//   //   To find your PC WiFi IP:
//   //     Windows: open CMD → type ipconfig → look for "IPv4 Address"
//   //     Mac/Linux: open Terminal → type ifconfig → look for "inet"
//   // Deployed server   → use your server's public IP or domain
//   // ───────────────────────────────────────────────────────────
//
//   static const String baseUrl = 'http://172.31.34.146:8000';
//
//   // Timeout — if server doesn't respond in 10 seconds, show error
//   static const Duration _timeout = Duration(seconds: 10);
//
//   static final Map<String, String> _headers = {
//     'Content-Type': 'application/json',
//     'Accept': 'application/json',
//   };
//
//   // ── Generic request wrapper ─────────────────────────────────
//   // Handles all errors in one place so every screen gets clean responses
//
//   static Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
//     try {
//       print("hello");
//       final response = await http
//           .post(
//             Uri.parse('$baseUrl$path'),
//             headers: _headers,
//             body: jsonEncode(body),
//           )
//           .timeout(_timeout);
//
//       return _handleResponse(response);
//
//     } on SocketException {
//       // No internet or server not running
//       return {'success': false, 'error': 'Cannot connect to server.\nMake sure FastAPI is running on your PC.'};
//     } on HttpException {
//       return {'success': false, 'error': 'Server error. Please try again.'};
//     } on FormatException {
//       return {'success': false, 'error': 'Invalid response from server.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Connection timed out.\nCheck that FastAPI is running.'};
//     }
//   }
//
//   static Future<Map<String, dynamic>> _get(String path) async {
//     try {
//       final response = await http
//           .get(Uri.parse('$baseUrl$path'), headers: _headers)
//           .timeout(_timeout);
//
//       return _handleResponse(response);
//     } on SocketException {
//       return {'success': false, 'error': 'Cannot connect to server.\nMake sure FastAPI is running on your PC.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Connection timed out.'};
//     }
//   }
//
//   static Future<Map<String, dynamic>> _put(String path, Map<String, dynamic> body) async {
//     try {
//       final response = await http
//           .put(
//             Uri.parse('$baseUrl$path'),
//             headers: _headers,
//             body: jsonEncode(body),
//           )
//           .timeout(_timeout);
//
//       return _handleResponse(response);
//     } on SocketException {
//       return {'success': false, 'error': 'Cannot connect to server.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Connection timed out.'};
//     }
//   }
//
//   static Future<Map<String, dynamic>> _patch(String path, Map<String, dynamic> body) async {
//     try {
//       final response = await http
//           .patch(
//             Uri.parse('$baseUrl$path'),
//             headers: _headers,
//             body: jsonEncode(body),
//           )
//           .timeout(_timeout);
//
//       return _handleResponse(response);
//     } on SocketException {
//       return {'success': false, 'error': 'Cannot connect to server.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Connection timed out.'};
//     }
//   }
//
//   // Parse response and add success flag
//   static Map<String, dynamic> _handleResponse(http.Response response) {
//     try {
//       final data = jsonDecode(response.body);
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         if (data is Map<String, dynamic>) {
//           return {'success': true, ...data};
//         } else if (data is List) {
//           return {'success': true, 'data': data};
//         }
//         return {'success': true, 'data': data};
//       } else {
//         // Server returned an error (400, 422, 500 etc.)
//         final detail = data['detail'] ?? 'Something went wrong (${response.statusCode})';
//         return {'success': false, 'error': detail.toString()};
//       }
//     } catch (_) {
//       return {'success': false, 'error': 'Could not read server response.'};
//     }
//   }
//
//   // ══════════════════════════════════════════════════════════
//   // AUTH ENDPOINTS
//   // ══════════════════════════════════════════════════════════
//
//   /// Send OTP to phone number
//   /// Returns: { success: true, message: "OTP sent" }
//   static Future<Map<String, dynamic>> sendOtp(String phone, {String role = 'customer'}) async {
//     print("checking");
//     return _post('/auth/send-otp', {'phone': phone, 'role': role});
//   }
//
//   /// Verify OTP — returns user info on success
//   /// Returns: { success: true, user_id: 1, name: "Ravi", phone: "+91...", role: "customer" }
//   static Future<Map<String, dynamic>> verifyOtp({
//     required String phone,
//     required String otpCode,
//     String name = '',
//     String role = 'customer',
//   }) async {
//     return _post('/auth/verify-otp', {
//       'phone':    phone,
//       'otp_code': otpCode,
//       'name':     name,
//       'role':     role,
//     });
//   }
//
//   // ══════════════════════════════════════════════════════════
//   // BOOKING ENDPOINTS (Customer App)
//   // ══════════════════════════════════════════════════════════
//
//   /// Create a new booking — also triggers Twilio SMS to matched workers
//   /// Returns: { success: true, booking_id: 4, workers_notified: 2, message: "..." }
//   static Future<Map<String, dynamic>> createBooking({
//     required String userName,
//     required String phone,
//     required String location,
//     required String address,
//     required String serviceCategory,
//     required String serviceType,
//     String remarks = '',
//   }) async {
//     return _post('/bookings/', {
//       'user_name':        userName,
//       'phone':            phone,
//       'location':         location,
//       'address':          address,
//       'service_category': serviceCategory,
//       'service_type':     serviceType,
//       'remarks':          remarks,
//     });
//   }
//
//   /// Get all bookings for a customer by phone
//   /// Returns: { success: true, data: [ {...}, {...} ] }
//   static Future<Map<String, dynamic>> getMyBookings(String phone) async {
//     try {
//       final response = await http
//           .get(
//         Uri.parse('$baseUrl/bookings/user/$phone'),
//         headers: _headers,
//       )
//           .timeout(_timeout);
//
//       if (response.statusCode == 200) {
//         final decoded = jsonDecode(response.body);
//
//         // FastAPI returns a plain list [] for this endpoint
//         if (decoded is List) {
//           return {'success': true, 'data': decoded};
//         }
//
//         // In case it returns a map
//         if (decoded is Map<String, dynamic>) {
//           return {'success': true, 'data': decoded['data'] ?? []};
//         }
//
//         return {'success': true, 'data': []};
//       } else {
//         final data = jsonDecode(response.body);
//         return {'success': false, 'error': data['detail'] ?? 'Failed to load bookings'};
//       }
//     } on SocketException {
//       return {'success': false, 'error': 'Cannot connect to server.\nMake sure FastAPI is running.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Connection timed out. Check server.'};
//     }
//   }
//
//   /// Get a single booking by ID
//   static Future<Map<String, dynamic>> getBooking(int bookingId) async {
//     return _get('/bookings/$bookingId');
//   }
//
//   // ══════════════════════════════════════════════════════════
//   // WORKER ENDPOINTS (Worker App)
//   // ══════════════════════════════════════════════════════════
//
//   /// Register a new service person
//   static Future<Map<String, dynamic>> registerWorker({
//     required String name,
//     required String phone,
//     required String address,
//     required List<String> locations,
//     required List<String> services,
//   }) async {
//     return _post('/workers/register', {
//       'name':      name,
//       'phone':     phone,
//       'address':   address,
//       'locations': locations,
//       'services':  services,
//     });
//   }
//
//   /// Get worker profile by ID
//   static Future<Map<String, dynamic>> getWorkerProfile(int workerId) async {
//     return _get('/workers/$workerId');
//   }
//
//   /// Get worker profile by phone
//   static Future<Map<String, dynamic>> getWorkerByPhone(String phone) async {
//     return _get('/workers/by-phone/$phone');
//   }
//
//   /// Update worker profile, locations, services
//   static Future<Map<String, dynamic>> updateWorker({
//     required int workerId,
//     String? name,
//     String? address,
//     List<String>? locations,
//     List<String>? services,
//     bool? isActive,
//   }) async {
//     final body = <String, dynamic>{};
//     if (name      != null) body['name']      = name;
//     if (address   != null) body['address']   = address;
//     if (locations != null) body['locations'] = locations;
//     if (services  != null) body['services']  = services;
//     if (isActive  != null) body['is_active'] = isActive;
//     return _put('/workers/$workerId', body);
//   }
//
//   /// Get all jobs assigned to a worker
//   /// Returns: { success: true, data: [ {...}, {...} ] }
//   static Future<Map<String, dynamic>> getWorkerJobs(int workerId) async {
//     return _get('/bookings/worker/$workerId');
//   }
//
//   /// Update booking status (worker marks contacted / completed)
//   static Future<Map<String, dynamic>> updateBookingStatus(int bookingId, String status) async {
//     return _patch('/bookings/$bookingId/status', {'status': status});
//   }
//
//   /// Toggle worker availability on/off
//   static Future<Map<String, dynamic>> toggleAvailability(int workerId) async {
//     return _get('/workers/$workerId/toggle-active');
//   }
//
//   // ══════════════════════════════════════════════════════════
//   // UPLOAD ID PROOF (Worker App)
//   // ══════════════════════════════════════════════════════════
//
//   /// Upload ID proof image for a worker
//   static Future<Map<String, dynamic>> uploadIdProof({
//     required int workerId,
//     required String filePath,
//   }) async {
//     try {
//       final request = http.MultipartRequest(
//         'POST',
//         Uri.parse('$baseUrl/workers/$workerId/upload-id-proof'),
//       );
//       request.files.add(await http.MultipartFile.fromPath('file', filePath));
//
//       final streamedResponse = await request.send().timeout(_timeout);
//       final response = await http.Response.fromStream(streamedResponse);
//       return _handleResponse(response);
//     } on SocketException {
//       return {'success': false, 'error': 'Cannot connect to server.'};
//     } catch (e) {
//       return {'success': false, 'error': 'Upload failed. Try again.'};
//     }
//   }
//
//   // ══════════════════════════════════════════════════════════
//   // CONNECTION TEST
//   // ══════════════════════════════════════════════════════════
//
//   /// Call this on app start to check if server is reachable
//   /// Returns: { success: true } or { success: false, error: "..." }
//   static Future<Map<String, dynamic>> testConnection() async {
//     return _get('/');
//   }
// }
