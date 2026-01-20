// 📊 Database Models for Flutter App
// Models represent database tables and handle data serialization

/// User model representing users table
class User {
  final int userId;
  final String userNumber;
  final String email;
  final String phone;
  final String fullName;
  final String userType; // 'regular', 'guest', 'admin'
  final bool isActive;
  final bool isVerified;
  final String? profileImage;
  final DateTime registrationDate;
  final DateTime? lastLogin;

  User({
    required this.userId,
    required this.userNumber,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.userType,
    required this.isActive,
    required this.isVerified,
    this.profileImage,
    required this.registrationDate,
    this.lastLogin,
  });

  /// Convert from JSON (API response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] ?? 0,
      userNumber: json['user_number'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      fullName: json['full_name'] ?? '',
      userType: json['user_type'] ?? 'regular',
      isActive: _convertToBool(json['is_active'], true),
      isVerified: _convertToBool(json['is_verified'], false),
      profileImage: json['profile_image'],
      registrationDate: DateTime.parse(
          json['registration_date'] ?? DateTime.now().toIso8601String()),
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'])
          : null,
    );
  }

  /// Convert to JSON (for API request)
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_number': userNumber,
      'email': email,
      'phone': phone,
      'full_name': fullName,
      'user_type': userType,
      'is_active': isActive,
      'is_verified': isVerified,
      'profile_image': profileImage,
      'registration_date': registrationDate.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    };
  }

  /// Helper function to convert int/bool to bool safely
  static bool _convertToBool(dynamic value, bool defaultValue) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return defaultValue;
  }

  @override
  String toString() {
    return 'User(id: $userId, name: $fullName, email: $email)';
  }
}

/// Booking model representing bookings table
class Booking {
  final int bookingId;
  final String bookingNumber;
  final int userId;
  final int serviceId;
  final String
      bookingStatus; // pending, confirmed, in_progress, completed, cancelled
  final String paymentStatus; // unpaid, partial, paid
  final String? paymentMethod;
  final double totalAmount;
  final String? additionalNotes;
  final DateTime bookingDate;
  final List<BookingItem>? items;
  final List<Address>? addresses;
  final Scheduling? scheduling;

  Booking({
    required this.bookingId,
    required this.bookingNumber,
    required this.userId,
    required this.serviceId,
    required this.bookingStatus,
    required this.paymentStatus,
    this.paymentMethod,
    required this.totalAmount,
    this.additionalNotes,
    required this.bookingDate,
    this.items,
    this.addresses,
    this.scheduling,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json['booking_id'] ?? 0,
      bookingNumber: json['booking_number'] ?? '',
      userId: json['user_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      bookingStatus: json['booking_status'] ?? 'pending',
      paymentStatus: json['payment_status'] ?? 'unpaid',
      paymentMethod: json['payment_method'],
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      additionalNotes: json['additional_notes'],
      bookingDate: DateTime.parse(
          json['booking_date'] ?? DateTime.now().toIso8601String()),
      items: json['items'] != null
          ? (json['items'] as List).map((i) => BookingItem.fromJson(i)).toList()
          : null,
      addresses: json['addresses'] != null
          ? (json['addresses'] as List).map((a) => Address.fromJson(a)).toList()
          : null,
      scheduling: json['scheduling'] != null
          ? Scheduling.fromJson(json['scheduling'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'booking_number': bookingNumber,
      'user_id': userId,
      'service_id': serviceId,
      'booking_status': bookingStatus,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      'additional_notes': additionalNotes,
      'booking_date': bookingDate.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Booking(id: $bookingNumber, status: $bookingStatus, amount: ₹$totalAmount)';
  }
}

/// Address model representing addresses table
class Address {
  final int addressId;
  final int bookingId;
  final String addressType; // pickup or delivery
  final String fullAddress;
  final String? streetAddress;
  final String? city;
  final String? state;
  final String? postalCode;
  final String country;
  final double? latitude;
  final double? longitude;

  Address({
    required this.addressId,
    required this.bookingId,
    required this.addressType,
    required this.fullAddress,
    this.streetAddress,
    this.city,
    this.state,
    this.postalCode,
    this.country = 'India',
    this.latitude,
    this.longitude,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      addressId: json['address_id'] ?? 0,
      bookingId: json['booking_id'] ?? 0,
      addressType: json['address_type'] ?? '',
      fullAddress: json['full_address'] ?? '',
      streetAddress: json['street_address'],
      city: json['city'],
      state: json['state'],
      postalCode: json['postal_code'],
      country: json['country'] ?? 'India',
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address_id': addressId,
      'booking_id': bookingId,
      'address_type': addressType,
      'full_address': fullAddress,
      'street_address': streetAddress,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() {
    return 'Address($addressType: $fullAddress)';
  }
}

/// BookingItem model representing booking_items table
class BookingItem {
  final int itemId;
  final int bookingId;
  final int? categoryId;
  final String itemName;
  final int quantity;
  final String? notes;

  BookingItem({
    required this.itemId,
    required this.bookingId,
    this.categoryId,
    required this.itemName,
    required this.quantity,
    this.notes,
  });

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      itemId: json['item_id'] ?? 0,
      bookingId: json['booking_id'] ?? 0,
      categoryId: json['category_id'],
      itemName: json['item_name'] ?? '',
      quantity: json['quantity'] ?? 1,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'booking_id': bookingId,
      'category_id': categoryId,
      'item_name': itemName,
      'quantity': quantity,
      'notes': notes,
    };
  }

  @override
  String toString() {
    return 'BookingItem($itemName x$quantity)';
  }
}

/// Scheduling model representing scheduling table
class Scheduling {
  final int scheduleId;
  final int bookingId;
  final DateTime shiftingDate;
  final String? shiftingTime;
  final DateTime? surveyDate;
  final String? surveyTime;
  final int? estimatedHours;
  final String? notes;

  Scheduling({
    required this.scheduleId,
    required this.bookingId,
    required this.shiftingDate,
    this.shiftingTime,
    this.surveyDate,
    this.surveyTime,
    this.estimatedHours,
    this.notes,
  });

  factory Scheduling.fromJson(Map<String, dynamic> json) {
    return Scheduling(
      scheduleId: json['schedule_id'] ?? 0,
      bookingId: json['booking_id'] ?? 0,
      shiftingDate: DateTime.parse(
          json['shifting_date'] ?? DateTime.now().toIso8601String()),
      shiftingTime: json['shifting_time'],
      surveyDate: json['survey_date'] != null
          ? DateTime.parse(json['survey_date'])
          : null,
      surveyTime: json['survey_time'],
      estimatedHours: json['estimated_hours'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schedule_id': scheduleId,
      'booking_id': bookingId,
      'shifting_date': shiftingDate.toIso8601String(),
      'shifting_time': shiftingTime,
      'survey_date': surveyDate?.toIso8601String(),
      'survey_time': surveyTime,
      'estimated_hours': estimatedHours,
      'notes': notes,
    };
  }

  @override
  String toString() {
    return 'Scheduling(shiftingDate: $shiftingDate, time: $shiftingTime)';
  }
}

/// Service model representing services table
class Service {
  final int serviceId;
  final String serviceName;
  final String? description;
  final String? iconCode;
  final bool isActive;

  Service({
    required this.serviceId,
    required this.serviceName,
    this.description,
    this.iconCode,
    this.isActive = true,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['service_id'] ?? 0,
      serviceName: json['service_name'] ?? '',
      description: json['description'],
      iconCode: json['icon_code'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'service_name': serviceName,
      'description': description,
      'icon_code': iconCode,
      'is_active': isActive,
    };
  }

  @override
  String toString() {
    return 'Service($serviceName)';
  }
}

/// Payment model representing payments table
class Payment {
  final int paymentId;
  final int bookingId;
  final int userId;
  final double amount;
  final String? paymentMethod;
  final String? transactionId;
  final String paymentStatus; // pending, processing, success, failed
  final String? remarks;
  final DateTime? paidAt;
  final DateTime createdAt;

  Payment({
    required this.paymentId,
    required this.bookingId,
    required this.userId,
    required this.amount,
    this.paymentMethod,
    this.transactionId,
    required this.paymentStatus,
    this.remarks,
    this.paidAt,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      paymentId: json['payment_id'] ?? 0,
      bookingId: json['booking_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      paymentMethod: json['payment_method'],
      transactionId: json['transaction_id'],
      paymentStatus: json['payment_status'] ?? 'pending',
      remarks: json['remarks'],
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_id': paymentId,
      'booking_id': bookingId,
      'user_id': userId,
      'amount': amount,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'payment_status': paymentStatus,
      'remarks': remarks,
      'paid_at': paidAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Payment(₹$amount, status: $paymentStatus)';
  }
}

/// Rating/Review model representing ratings_reviews table
class Review {
  final int reviewId;
  final int bookingId;
  final int userId;
  final int rating; // 1-5
  final String? comment;
  final DateTime reviewDate;

  Review({
    required this.reviewId,
    required this.bookingId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.reviewDate,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      reviewId: json['review_id'] ?? 0,
      bookingId: json['booking_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      rating: json['rating'] ?? 5,
      comment: json['comment'],
      reviewDate: DateTime.parse(
          json['review_date'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'review_id': reviewId,
      'booking_id': bookingId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
      'review_date': reviewDate.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Review($rating stars)';
  }
}

/// SupportTicket model representing support_tickets table
class SupportTicket {
  final int ticketId;
  final String ticketNumber;
  final int? bookingId;
  final int userId;
  final String subject;
  final String? description;
  final String priority; // low, medium, high, urgent
  final String status; // open, in_progress, resolved, closed
  final int? assignedTo;
  final DateTime createdAt;
  final DateTime? closedAt;

  SupportTicket({
    required this.ticketId,
    required this.ticketNumber,
    this.bookingId,
    required this.userId,
    required this.subject,
    this.description,
    required this.priority,
    required this.status,
    this.assignedTo,
    required this.createdAt,
    this.closedAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      ticketId: json['ticket_id'] ?? 0,
      ticketNumber: json['ticket_number'] ?? '',
      bookingId: json['booking_id'],
      userId: json['user_id'] ?? 0,
      subject: json['subject'] ?? '',
      description: json['description'],
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'open',
      assignedTo: json['assigned_to'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      closedAt:
          json['closed_at'] != null ? DateTime.parse(json['closed_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ticket_id': ticketId,
      'ticket_number': ticketNumber,
      'booking_id': bookingId,
      'user_id': userId,
      'subject': subject,
      'description': description,
      'priority': priority,
      'status': status,
      'assigned_to': assignedTo,
      'created_at': createdAt.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'SupportTicket($ticketNumber, $status)';
  }
}

/// OTP Verification model representing otp_verification table
class OTPVerification {
  final int? otpId;
  final int? userId;
  final String email;
  final String otpCode;
  final String verificationType; // 'email', 'phone', 'password_reset'
  final bool isVerified;
  final int attempts;
  final int maxAttempts;
  final DateTime expiresAt;
  final DateTime createdAt;

  OTPVerification({
    this.otpId,
    this.userId,
    required this.email,
    required this.otpCode,
    required this.verificationType,
    required this.isVerified,
    required this.attempts,
    required this.maxAttempts,
    required this.expiresAt,
    required this.createdAt,
  });

  /// Check if OTP is expired
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Get remaining attempts
  int get remainingAttempts => maxAttempts - attempts;

  /// Get minutes until expiration
  int get minutesUntilExpiry {
    final difference = expiresAt.difference(DateTime.now());
    return difference.inMinutes.clamp(0, double.infinity).toInt();
  }

  /// Check if OTP is still valid
  bool get isValid => !isExpired && !isVerified && attempts < maxAttempts;

  /// Convert from JSON (API response)
  factory OTPVerification.fromJson(Map<String, dynamic> json) {
    return OTPVerification(
      otpId: json['otp_id'],
      userId: json['user_id'],
      email: json['email'] ?? '',
      otpCode: json['otp_code'] ?? '',
      verificationType: json['verification_type'] ?? 'email',
      isVerified: json['is_verified'] ?? false,
      attempts: json['attempts'] ?? 0,
      maxAttempts: json['max_attempts'] ?? 5,
      expiresAt: DateTime.parse(
          json['expires_at'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  /// Convert to JSON (for API request)
  Map<String, dynamic> toJson() {
    return {
      'otp_id': otpId,
      'user_id': userId,
      'email': email,
      'otp_code': otpCode,
      'verification_type': verificationType,
      'is_verified': isVerified,
      'attempts': attempts,
      'max_attempts': maxAttempts,
      'expires_at': expiresAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'OTPVerification($email, $verificationType, verified: $isVerified)';
  }
}
