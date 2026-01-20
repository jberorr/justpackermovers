class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isGuest;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.isGuest,
    required this.createdAt,
  });

  @override
  String toString() {
    return '''User(
      id: $id,
      name: $name,
      email: $email,
      phone: $phone,
      isGuest: $isGuest,
      createdAt: $createdAt
    )''';
  }
}

class GuestAuthService {
  static final GuestAuthService _instance = GuestAuthService._internal();

  User? _currentUser;

  // Test users for development
  final Map<String, String> _testUsers = {
    'test@example.com': 'password123',
    'user@justpackermover.com': 'test123',
  };

  factory GuestAuthService() {
    return _instance;
  }

  GuestAuthService._internal();

  User? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  bool get isGuest => _currentUser?.isGuest ?? false;

  /// Login as guest user
  Future<void> loginAsGuest() async {
    await Future.delayed(const Duration(milliseconds: 500));

    _currentUser = User(
      id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Guest User',
      email: 'guest@justpackermover.com',
      phone: '',
      isGuest: true,
      createdAt: DateTime.now(),
    );

    print('🔓 Guest Login Successful');
  }

  /// Login with email and password
  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Validate test users
    if (_testUsers.containsKey(email)) {
      if (_testUsers[email] == password) {
        _currentUser = User(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          name: email.split('@')[0].toUpperCase(),
          email: email,
          phone: '+91-9999999999',
          isGuest: false,
          createdAt: DateTime.now(),
        );

        print('✅ Login Successful: $email');
        return {'success': true, 'message': 'Login successful'};
      } else {
        return {'success': false, 'message': 'Invalid password'};
      }
    }

    return {'success': false, 'message': 'User not found'};
  }

  /// Register new user with email
  Future<Map<String, dynamic>> registerWithEmail({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Validation
    if (name.isEmpty) {
      return {'success': false, 'message': 'Name is required'};
    }
    if (email.isEmpty || !email.contains('@')) {
      return {'success': false, 'message': 'Valid email is required'};
    }
    if (phone.isEmpty || phone.length < 10) {
      return {'success': false, 'message': 'Valid phone number is required'};
    }
    if (password.isEmpty || password.length < 6) {
      return {
        'success': false,
        'message': 'Password must be at least 6 characters'
      };
    }
    if (password != confirmPassword) {
      return {'success': false, 'message': 'Passwords do not match'};
    }

    // Check if user already exists
    if (_testUsers.containsKey(email)) {
      return {'success': false, 'message': 'Email already registered'};
    }

    // Register user
    _testUsers[email] = password;
    _currentUser = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      isGuest: false,
      createdAt: DateTime.now(),
    );

    print('✅ Registration Successful: $email');
    return {'success': true, 'message': 'Registration successful'};
  }

  /// Verify OTP (simulated)
  Future<Map<String, dynamic>> verifyOTP({
    required String email,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Simulate OTP verification - any 4 digit code works for testing
    if (otp.length == 4 && int.tryParse(otp) != null) {
      print('✅ OTP Verified for: $email');
      return {'success': true, 'message': 'OTP verified successfully'};
    }

    return {'success': false, 'message': 'Invalid OTP'};
  }

  /// Send OTP (simulated)
  Future<Map<String, dynamic>> sendOTP({required String email}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate random 4-digit OTP for demo
    final otp = (1000 + (DateTime.now().millisecond % 9000)).toString();

    print('📧 OTP sent to $email: $otp');
    return {'success': true, 'message': 'OTP sent to your email', 'otp': otp};
  }

  /// Reset password with OTP
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (newPassword.isEmpty || newPassword.length < 6) {
      return {
        'success': false,
        'message': 'Password must be at least 6 characters'
      };
    }

    if (newPassword != confirmPassword) {
      return {'success': false, 'message': 'Passwords do not match'};
    }

    // Update password
    if (_testUsers.containsKey(email)) {
      _testUsers[email] = newPassword;
      print('✅ Password reset for: $email');
      return {'success': true, 'message': 'Password reset successful'};
    }

    return {'success': false, 'message': 'User not found'};
  }

  /// Logout user
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    print('🚪 Logged out');
  }

  /// Set logged-in user (for database auth)
  void setLoggedInUser({
    required String id,
    required String name,
    required String email,
    required String phone,
  }) {
    _currentUser = User(
      id: id,
      name: name,
      email: email,
      phone: phone,
      isGuest: false,
      createdAt: DateTime.now(),
    );
  }

  /// Get test credentials for development
  String getTestCredentials() {
    return '''
    Test Users Available:
    Email: test@example.com
    Password: password123
    
    OR
    
    Email: user@justpackermover.com
    Password: test123
    ''';
  }
}
