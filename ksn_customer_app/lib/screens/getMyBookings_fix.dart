// ============================================================
// REPLACE getMyBookings method in lib/services/api_service.dart
// ============================================================
//
// The FastAPI endpoint /bookings/user/{phone} returns a LIST directly.
// This fixed version handles that correctly.
// ============================================================

  /// Get all bookings for a customer by phone
  /// FastAPI returns a LIST directly — not wrapped in an object

