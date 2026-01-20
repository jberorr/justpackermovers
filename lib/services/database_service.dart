import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/database_models.dart';

/// Database Service
/// Handles all communication with the MySQL backend API
/// with persistent authentication storage
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  // API endpoint - XAMPP Local Server
  static const String _baseUrl = 'http://localhost:5000/api';
  static const Duration _timeout = Duration(seconds: 30);

  // Persistent storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userDataKey = 'user_data';

  String? _authToken;
  int? _currentUserId;
  User? _currentUser;
  late SharedPreferences _prefs;
  bool _initialized = false;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Initialize persistent storage
  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
    await _restoreAuthFromStorage();
  }

  /// Restore authentication from persistent storage
  Future<void> _restoreAuthFromStorage() async {
    try {
      final token = _prefs.getString(_tokenKey);
      final userId = _prefs.getInt(_userIdKey);
      final userDataJson = _prefs.getString(_userDataKey);

      if (token != null && userId != null && userDataJson != null) {
        _authToken = token;
        _currentUserId = userId;
        _currentUser = User.fromJson(jsonDecode(userDataJson));
        print('✅ Session restored from storage: User ID $_currentUserId');
      }
    } catch (e) {
      print('ERROR: Failed to restore auth from storage: $e');
    }
  }

  /// Save authentication to persistent storage
  Future<void> _saveAuthToStorage() async {
    try {
      if (_authToken != null &&
          _currentUserId != null &&
          _currentUser != null) {
        await _prefs.setString(_tokenKey, _authToken!);
        await _prefs.setInt(_userIdKey, _currentUserId!);
        await _prefs.setString(
            _userDataKey, jsonEncode(_currentUser!.toJson()));
        print('✅ Session saved to storage: User ID $_currentUserId');
      }
    } catch (e) {
      print('ERROR: Failed to save auth to storage: $e');
    }
  }

  /// Clear all authentication from persistent storage
  Future<void> _clearAuthFromStorage() async {
    try {
      await _prefs.remove(_tokenKey);
      await _prefs.remove(_userIdKey);
      await _prefs.remove(_userDataKey);
      print('✅ Session cleared from storage');
    } catch (e) {
      print('ERROR: Failed to clear auth from storage: $e');
    }
  }

  /// Get current user ID
  int? get currentUserId => _currentUserId;

  /// Get current user
  User? get currentUser => _currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated =>
      _authToken != null && _currentUser != null && _currentUserId != null;

  /// Set authentication token
  Future<void> setAuthToken(String token) async {
    _authToken = token;
    await _saveAuthToStorage();
  }

  /// Set current user ID
  Future<void> setCurrentUserId(int userId) async {
    _currentUserId = userId;
    await _saveAuthToStorage();
  }

  /// Set current user
  Future<void> setCurrentUser(User user) async {
    _currentUser = user;
    _currentUserId = user.userId;
    await _saveAuthToStorage();
  }

  /// Clear authentication and user data (logout)
  Future<void> clearAuth() async {
    _authToken = null;
    _currentUser = null;
    _currentUserId = null;
    await _clearAuthFromStorage();
    print('✅ Local auth state cleared');
  }

  /// Get common headers with auth
  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };
  }

  // ═══════════════════════════════════════════════════════════════
  // USER OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Register a new user
  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String phone,
    required String fullName,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/users/register'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'phone': phone,
              'full_name': fullName,
              'password': password,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        _authToken = data['token'];
        _currentUser = user;
        _currentUserId = user.userId;
        await _saveAuthToStorage();
        return {'success': true, 'data': user, 'token': data['token']};
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Login user
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/users/login'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);
        _authToken = data['token'];
        _currentUser = user;
        _currentUserId = user.userId;
        await _saveAuthToStorage();
        return {
          'success': true,
          'data': user,
          'token': data['token'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get user by ID
  Future<User?> getUserById(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/$userId'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data['user']);
      }
      return null;
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  /// Update user profile
  Future<bool> updateUserProfile({
    required int userId,
    required String fullName,
    required String phone,
    String? profileImage,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$userId'),
            headers: _getHeaders(),
            body: jsonEncode({
              'full_name': fullName,
              'phone': phone,
              'profile_image': profileImage,
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // BOOKING OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Create a new booking
  Future<Map<String, dynamic>> createBooking({
    required int userId,
    required int serviceId,
    required double totalAmount,
    required String fromAddress,
    required String toAddress,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> addresses,
    required Map<String, dynamic> scheduling,
    String? notes,
  }) async {
    try {
      print('DEBUG: Sending booking to backend...');
      print('User ID: $userId, Service ID: $serviceId');
      print('Items: ${items.length}');
      print('Addresses: ${addresses.length}');

      final payload = {
        'user_id': userId,
        'service_id': serviceId,
        'total_amount': totalAmount,
        'additional_notes': notes ?? '',
        'items': items,
        'addresses': addresses,
        'scheduling': scheduling,
      };

      print('DEBUG: Payload prepared');

      final response = await http
          .post(
            Uri.parse('$_baseUrl/bookings'),
            headers: _getHeaders(),
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'booking': data['booking'],
          'bookingNumber': data['booking_number'] ??
              data['booking']?['booking_number'] ??
              'BOOKING_${DateTime.now().millisecondsSinceEpoch}',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to create booking'
        };
      }
    } catch (e) {
      print('DEBUG: Exception during booking creation: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get user bookings
  Future<List<Booking>> getUserBookings(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/$userId/bookings'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> bookingsList = data['bookings'];
        return bookingsList.map((b) => Booking.fromJson(b)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching bookings: $e');
      return [];
    }
  }

  /// Get booking details
  Future<Booking?> getBookingDetails(int bookingId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/bookings/$bookingId'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Booking.fromJson(data['booking']);
      }
      return null;
    } catch (e) {
      print('Error fetching booking: $e');
      return null;
    }
  }

  /// Update booking status
  Future<bool> updateBookingStatus({
    required int bookingId,
    required String newStatus,
    String? reason,
  }) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_baseUrl/bookings/$bookingId/status'),
            headers: _getHeaders(),
            body: jsonEncode({
              'booking_status': newStatus,
              'reason': reason,
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating booking status: $e');
      return false;
    }
  }

  /// Cancel booking
  Future<bool> cancelBooking({
    required int bookingId,
    required String reason,
  }) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_baseUrl/bookings/$bookingId/cancel'),
            headers: _getHeaders(),
            body: jsonEncode({
              'cancellation_reason': reason,
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error cancelling booking: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Process payment
  Future<Map<String, dynamic>> processPayment({
    required int bookingId,
    required int userId,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/payments'),
            headers: _getHeaders(),
            body: jsonEncode({
              'booking_id': bookingId,
              'user_id': userId,
              'amount': amount,
              'payment_method': paymentMethod,
              'payment_status': 'processing',
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'payment': Payment.fromJson(data['payment']),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get booking payments
  Future<List<Payment>> getBookingPayments(int bookingId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/bookings/$bookingId/payments'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> paymentsList = data['payments'];
        return paymentsList.map((p) => Payment.fromJson(p)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching payments: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SERVICE OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Get all services
  Future<List<Service>> getServices() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/services'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> servicesList = data['services'];
        return servicesList.map((s) => Service.fromJson(s)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching services: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // REVIEW OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Submit review for booking
  Future<bool> submitReview({
    required int bookingId,
    required int userId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/bookings/$bookingId/review'),
            headers: _getHeaders(),
            body: jsonEncode({
              'user_id': userId,
              'rating': rating,
              'comment': comment,
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 201;
    } catch (e) {
      print('Error submitting review: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SUPPORT TICKET OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Create support ticket
  Future<Map<String, dynamic>> createSupportTicket({
    required int userId,
    required String subject,
    required String description,
    int? bookingId,
    String priority = 'medium',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/support-tickets'),
            headers: _getHeaders(),
            body: jsonEncode({
              'user_id': userId,
              'booking_id': bookingId,
              'subject': subject,
              'description': description,
              'priority': priority,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'ticket': SupportTicket.fromJson(data['ticket']),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get user support tickets
  Future<List<SupportTicket>> getUserTickets(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/$userId/support-tickets'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> ticketsList = data['tickets'];
        return ticketsList.map((t) => SupportTicket.fromJson(t)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching tickets: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // OTP OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Send OTP for email verification
  Future<Map<String, dynamic>> sendOTP({
    required String email,
    required String verificationType, // 'email', 'phone', 'password_reset'
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/otp/send'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'verification_type': verificationType,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Verify OTP
  Future<Map<String, dynamic>> verifyOTP({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/otp/verify'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'otp': otp,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ADVANCED OTP OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Generate OTP with database storage
  /// Calls sp_generate_otp stored procedure
  Future<Map<String, dynamic>> generateOTP({
    required String email,
    int? userId,
    required String verificationType, // 'email', 'phone', 'password_reset'
    int validityMinutes = 10,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/otp/generate'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'user_id': userId,
              'verification_type': verificationType,
              'validity_minutes': validityMinutes,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'otp_code': data['otp_code'], // For testing/development only
          'message': data['message'],
          'expires_in_minutes': validityMinutes,
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error generating OTP: $e'};
    }
  }

  /// Verify OTP with validation logic
  /// Checks expiration, attempts, and validates code
  Future<Map<String, dynamic>> verifyOTPAdvanced({
    required String email,
    required String otpCode,
    required String verificationType,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/otp/verify-advanced'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'otp_code': otpCode,
              'verification_type': verificationType,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'user_id': data['user_id'],
          'message': data['message'],
          'data': data['otp'] != null
              ? OTPVerification.fromJson(data['otp'])
              : null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'],
          'attempts_remaining': errorData['attempts_remaining'] ?? 0,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error verifying OTP: $e'};
    }
  }

  /// Get OTP status without revealing the code
  /// Returns expiration time and remaining attempts
  Future<Map<String, dynamic>> getOTPStatus({
    required String email,
    required String verificationType,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
                '$_baseUrl/otp/status?email=$email&type=$verificationType'),
            headers: _getHeaders(),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'is_active': data['is_active'],
          'attempts_remaining': data['attempts_remaining'],
          'expires_in_minutes': data['expires_in_minutes'],
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error fetching OTP status: $e'};
    }
  }

  /// Resend OTP (generates new OTP and invalidates previous one)
  Future<Map<String, dynamic>> resendOTP({
    required String email,
    int? userId,
    required String verificationType,
    int validityMinutes = 10,
  }) async {
    try {
      // Invalidate previous OTP
      await invalidateOTP(
        email: email,
        verificationType: verificationType,
      );

      // Generate new OTP
      return await generateOTP(
        email: email,
        userId: userId,
        verificationType: verificationType,
        validityMinutes: validityMinutes,
      );
    } catch (e) {
      return {'success': false, 'message': 'Error resending OTP: $e'};
    }
  }

  /// Invalidate/revoke OTP after successful verification
  Future<Map<String, dynamic>> invalidateOTP({
    required String email,
    required String verificationType,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/otp/invalidate'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'verification_type': verificationType,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error invalidating OTP: $e'};
    }
  }

  /// Verify user email after successful OTP verification
  /// Marks user as verified in database
  Future<Map<String, dynamic>> verifyUserEmail({
    required int userId,
    required String email,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/users/$userId/verify-email'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error verifying email: $e'};
    }
  }

  /// Register user with OTP verification
  /// Complete flow: Generate OTP → Verify OTP → Mark as verified
  Future<Map<String, dynamic>> registerWithOTPVerification({
    required String email,
    required String phone,
    required String fullName,
    required String password,
    required String otpCode,
  }) async {
    try {
      // Step 1: Register user
      final registerResult = await registerUser(
        email: email,
        phone: phone,
        fullName: fullName,
        password: password,
      );

      if (!registerResult['success']) {
        return registerResult;
      }

      final user = registerResult['data'] as User;

      // Step 2: Verify OTP
      final verifyResult = await verifyOTPAdvanced(
        email: email,
        otpCode: otpCode,
        verificationType: 'email',
      );

      if (!verifyResult['success']) {
        return verifyResult;
      }

      // Step 3: Mark user as verified
      final userVerifyResult = await verifyUserEmail(
        userId: user.userId,
        email: email,
      );

      if (!userVerifyResult['success']) {
        return userVerifyResult;
      }

      return {
        'success': true,
        'message': 'User registered and verified successfully',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error in registration with OTP: $e'
      };
    }
  }

  /// Password reset with OTP verification
  /// Complete flow: Verify OTP → Update password → Invalidate OTP
  Future<Map<String, dynamic>> resetPasswordWithOTP({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    try {
      // Step 1: Verify OTP
      final verifyResult = await verifyOTPAdvanced(
        email: email,
        otpCode: otpCode,
        verificationType: 'password_reset',
      );

      if (!verifyResult['success']) {
        return verifyResult;
      }

      // Step 2: Update password
      final updateResult = await http
          .post(
            Uri.parse('$_baseUrl/users/reset-password'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
              'new_password': newPassword,
            }),
          )
          .timeout(_timeout);

      if (updateResult.statusCode != 200) {
        return {
          'success': false,
          'message': jsonDecode(updateResult.body)['message']
        };
      }

      // Step 3: Invalidate OTP
      await invalidateOTP(
        email: email,
        verificationType: 'password_reset',
      );

      return {
        'success': true,
        'message': 'Password reset successfully',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error resetting password: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PROFILE UPDATE OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Update username
  Future<Map<String, dynamic>> updateUsername({
    required int userId,
    required String fullName,
  }) async {
    try {
      print(
          'DEBUG: Updating username for user $userId with token: ${_authToken != null ? 'YES' : 'NO'}');

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/users/$userId/username'),
            headers: _getHeaders(),
            body: jsonEncode({
              'full_name': fullName,
            }),
          )
          .timeout(_timeout);

      print('DEBUG: Update username response status: ${response.statusCode}');
      print('DEBUG: Update username response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedUser = User.fromJson(data['user']);
        _currentUser = updatedUser;
        await _saveAuthToStorage();
        print('DEBUG: Username updated successfully');
        return {
          'success': true,
          'message': data['message'],
          'user': updatedUser,
        };
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized - Token may be invalid or expired');
        return {
          'success': false,
          'message': 'Unauthorized. Please login again.'
        };
      } else {
        final errorData = jsonDecode(response.body);
        print('ERROR: Update failed - ${errorData['message']}');
        return {
          'success': false,
          'message': errorData['message'] ?? 'Update failed'
        };
      }
    } catch (e) {
      print('ERROR: Exception in updateUsername: $e');
      return {'success': false, 'message': 'Error updating username: $e'};
    }
  }

  /// Update email
  Future<Map<String, dynamic>> updateEmail({
    required int userId,
    required String email,
  }) async {
    try {
      print(
          'DEBUG: Updating email for user $userId with token: ${_authToken != null ? 'YES' : 'NO'}');

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/users/$userId/email'),
            headers: _getHeaders(),
            body: jsonEncode({
              'email': email,
            }),
          )
          .timeout(_timeout);

      print('DEBUG: Update email response status: ${response.statusCode}');
      print('DEBUG: Update email response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedUser = User.fromJson(data['user']);
        _currentUser = updatedUser;
        await _saveAuthToStorage();
        print('DEBUG: Email updated successfully');
        return {
          'success': true,
          'message': data['message'],
          'user': updatedUser,
        };
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized - Token may be invalid or expired');
        return {
          'success': false,
          'message': 'Unauthorized. Please login again.'
        };
      } else {
        final errorData = jsonDecode(response.body);
        print('ERROR: Update failed - ${errorData['message']}');
        return {
          'success': false,
          'message': errorData['message'] ?? 'Update failed'
        };
      }
    } catch (e) {
      print('ERROR: Exception in updateEmail: $e');
      return {'success': false, 'message': 'Error updating email: $e'};
    }
  }

  /// Update phone number
  Future<Map<String, dynamic>> updatePhoneNumber({
    required int userId,
    required String phone,
  }) async {
    try {
      print(
          'DEBUG: Updating phone for user $userId with token: ${_authToken != null ? 'YES' : 'NO'}');

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/users/$userId/phone'),
            headers: _getHeaders(),
            body: jsonEncode({
              'phone': phone,
            }),
          )
          .timeout(_timeout);

      print('DEBUG: Update phone response status: ${response.statusCode}');
      print('DEBUG: Update phone response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedUser = User.fromJson(data['user']);
        _currentUser = updatedUser;
        await _saveAuthToStorage();
        print('DEBUG: Phone updated successfully');
        return {
          'success': true,
          'message': data['message'],
          'user': updatedUser,
        };
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized - Token may be invalid or expired');
        return {
          'success': false,
          'message': 'Unauthorized. Please login again.'
        };
      } else {
        final errorData = jsonDecode(response.body);
        print('ERROR: Update failed - ${errorData['message']}');
        return {
          'success': false,
          'message': errorData['message'] ?? 'Update failed'
        };
      }
    } catch (e) {
      print('ERROR: Exception in updatePhoneNumber: $e');
      return {'success': false, 'message': 'Error updating phone: $e'};
    }
  }

  /// Update profile picture
  Future<Map<String, dynamic>> updateProfilePicture({
    required int userId,
    required String profileImage, // Base64 encoded image
  }) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$_baseUrl/users/$userId'),
            headers: _getHeaders(),
            body: jsonEncode({
              'profile_image': profileImage,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'user': User.fromJson(data['user']),
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message']
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error updating profile picture: $e'
      };
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // UTILITY METHODS
  // ═══════════════════════════════════════════════════════════════
}
