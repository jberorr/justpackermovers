import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiClient {
  // Configure based on your environment
  static const String _baseUrl = 'http://localhost:5000/api';

  // For Android Emulator: 'http://10.0.2.2:5000/api'
  // For iOS Simulator: 'http://localhost:5000/api'
  // For Physical Device: 'http://YOUR_IP_ADDRESS:5000/api'

  static const Duration _timeoutDuration = Duration(seconds: 30);

  /// Health Check
  static Future<bool> healthCheck() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(_timeoutDuration);
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Health check failed: $e');
      return false;
    }
  }

  /// Create a new booking
  static Future<Map<String, dynamic>> createBooking({
    required String userId,
    required String customerName,
    required String customerPhone,
    required String serviceType,
    required String pickupAddress,
    required String dropAddress,
    required String shiftingDate,
    required String shiftingTime,
    required String surveyDate,
    required String surveyTime,
    required List<Map<String, dynamic>> items,
    required String notes,
    required double estimatedCost,
  }) async {
    try {
      final body = jsonEncode({
        'userId': userId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'serviceType': serviceType,
        'pickupAddress': pickupAddress,
        'dropAddress': dropAddress,
        'shiftingDate': shiftingDate,
        'shiftingTime': shiftingTime,
        'surveyDate': surveyDate,
        'surveyTime': surveyTime,
        'items': items,
        'notes': notes,
        'estimatedCost': estimatedCost,
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl/bookings/create'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create booking: ${response.body}');
      }
    } catch (e) {
      throw Exception('Booking creation error: $e');
    }
  }

  /// Get all bookings for a user
  static Future<List<Map<String, dynamic>>> getUserBookings(
    String userId,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/bookings/user/$userId'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['bookings'] ?? []);
      } else {
        throw Exception('Failed to fetch bookings');
      }
    } catch (e) {
      throw Exception('Fetch bookings error: $e');
    }
  }

  /// Get booking details by ID
  static Future<Map<String, dynamic>> getBookingDetails(
    String bookingId,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/bookings/$bookingId'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Booking not found');
      }
    } catch (e) {
      throw Exception('Fetch booking error: $e');
    }
  }

  /// Update booking status
  static Future<bool> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    try {
      final validStatuses = [
        'pending',
        'confirmed',
        'in-progress',
        'completed',
        'cancelled'
      ];
      if (!validStatuses.contains(status)) {
        throw Exception('Invalid status: $status');
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/bookings/$bookingId/status'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'status': status}),
          )
          .timeout(_timeoutDuration);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Update status error: $e');
    }
  }

  /// Cancel a booking
  static Future<bool> cancelBooking(String bookingId) async {
    try {
      final response = await http
          .delete(Uri.parse('$_baseUrl/bookings/$bookingId'))
          .timeout(_timeoutDuration);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Cancel booking error: $e');
    }
  }

  /// Get user profile
  static Future<Map<String, dynamic>> getUserProfile(String userId) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/users/$userId'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('User not found');
      }
    } catch (e) {
      throw Exception('Fetch user error: $e');
    }
  }

  /// Update user profile
  static Future<bool> updateUserProfile(
    String userId, {
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String state,
    required String pincode,
  }) async {
    try {
      final body = jsonEncode({
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'city': city,
        'state': state,
        'pincode': pincode,
      });

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$userId'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeoutDuration);

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Update profile error: $e');
    }
  }

  /// Get all bookings (admin only)
  static Future<List<Map<String, dynamic>>> getAllBookings() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/admin/bookings'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['bookings'] ?? []);
      } else {
        throw Exception('Failed to fetch bookings');
      }
    } catch (e) {
      throw Exception('Fetch bookings error: $e');
    }
  }

  /// Get bookings by status (admin only)
  static Future<List<Map<String, dynamic>>> getBookingsByStatus(
    String status,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/admin/bookings/status/$status'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['bookings'] ?? []);
      } else {
        throw Exception('Failed to fetch bookings');
      }
    } catch (e) {
      throw Exception('Fetch bookings error: $e');
    }
  }

  /// Get dashboard statistics (admin only)
  static Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/admin/statistics'))
          .timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['statistics'] ?? {};
      } else {
        throw Exception('Failed to fetch statistics');
      }
    } catch (e) {
      throw Exception('Fetch statistics error: $e');
    }
  }
}
