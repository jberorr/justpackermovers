/// Model class to handle user details from Google Sign-In
/// This class serves as a wrapper to avoid type casting issues with PigeonUserDetails
class PigeonUserDetails {
  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String? serverAuthCode;

  PigeonUserDetails({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
    this.serverAuthCode,
  }) : assert(id.isNotEmpty, 'User ID cannot be empty');

  /// Factory constructor to create from a Map (useful for serialization)
  factory PigeonUserDetails.fromMap(Map<String, dynamic> data) {
    return PigeonUserDetails(
      id: _safeStringValue(data['id']) ?? 'unknown_user',
      email: _safeStringValue(data['email']),
      displayName: _safeStringValue(data['displayName']),
      photoUrl: _safeStringValue(data['photoUrl']),
      serverAuthCode: _safeStringValue(data['serverAuthCode']),
    );
  }

  /// Safely extract string value from dynamic data, handling Lists and other types
  static String? _safeStringValue(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    if (value is List) {
      // If it's a list, try to get the first element
      if (value.isEmpty) return null;
      final first = value.first;
      return first is String ? (first.isEmpty ? null : first) : null;
    }
    // Convert other types to string
    return value.toString();
  }

  /// Convert to Map for serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'serverAuthCode': serverAuthCode,
    };
  }

  /// Create a copy with modified fields
  PigeonUserDetails copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? serverAuthCode,
  }) {
    return PigeonUserDetails(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      serverAuthCode: serverAuthCode ?? this.serverAuthCode,
    );
  }

  @override
  String toString() =>
      'PigeonUserDetails(id: $id, email: $email, displayName: $displayName, photoUrl: $photoUrl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PigeonUserDetails &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}
