
// ============================================================
// AUTH USER MODEL
// ============================================================

class AuthUser {
  final int id;
  final String name;
  final String email;
  final String mobile;
  final String role;
  final String clientCode;
  final bool isActive;

  // Blocked account information
  final bool isBlocked;
  final String blockedReason;
  final String? blockedAt;
  final int? blockedBy;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.role,
    required this.clientCode,
    required this.isActive,
    this.isBlocked = false,
    this.blockedReason = '',
    this.blockedAt,
    this.blockedBy,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      clientCode: json['client_code']?.toString() ?? '',
      isActive: json['is_active'] == true,
      isBlocked: json['is_blocked'] == true,
      blockedReason: json['blocked_reason']?.toString() ?? '',
      blockedAt: json['blocked_at']?.toString(),
      blockedBy: (json['blocked_by'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile': mobile,
      'role': role,
      'client_code': clientCode,
      'is_active': isActive,
      'is_blocked': isBlocked,
      'blocked_reason': blockedReason,
      'blocked_at': blockedAt,
      'blocked_by': blockedBy,
    };
  }

  bool get isAdmin {
    return role == 'platform_admin' ||
        role == 'admin' ||
        role == 'super_admin';
  }
}

// ============================================================
// OTP FLOW
// ============================================================

enum OtpFlow {
  login,
  signup,
}

// ============================================================
// MOBILE SIGNUP REQUEST
// ============================================================

class MobileSignupRequest {
  // Required personal information
  final String name;
  final String firstName;
  final String lastName;
  final String email;
  final String dateOfBirth;
  final String mobile;
  final String gender;

  // Location and professional information
  final String state;
  final String district;
  final String designation;
  final String address;

  // KYC information
  final String aadharNumber;
  final String panNumber;
  final String aadharImageUrl;
  final String panImageUrl;

  // Emergency contact information
  final String relationName;
  final String relationMobile;

  // Profile photo
  final String profilePhotoUrl;

  const MobileSignupRequest({
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.dateOfBirth,
    required this.mobile,
    required this.gender,
    this.state = '',
    this.district = '',
    this.designation = '',
    this.aadharNumber = '',
    this.panNumber = '',
    this.aadharImageUrl = '',
    this.panImageUrl = '',
    this.relationName = '',
    this.relationMobile = '',
    this.address = '',
    this.profilePhotoUrl = '',
  });

  // ==========================================================
  // CONVERT SIGNUP REQUEST TO API PAYLOAD
  // ==========================================================

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'mobile': mobile.trim(),
      'name': name.trim(),
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': email.trim(),
      'date_of_birth': dateOfBirth.trim(),
      'gender': gender.trim(),
    };

    // Optional fields are included only when a value exists.
    void addOptional(String key, String value) {
      final cleaned = value.trim();

      if (cleaned.isNotEmpty) {
        data[key] = cleaned;
      }
    }

    addOptional('state', state);
    addOptional('district', district);
    addOptional('designation', designation);
    addOptional('aadhar_number', aadharNumber);
    addOptional('pan_number', panNumber);
    addOptional('aadhar_image_url', aadharImageUrl);
    addOptional('pan_image_url', panImageUrl);
    addOptional('relation_name', relationName);
    addOptional('relation_mobile', relationMobile);
    addOptional('address', address);
    addOptional('profile_photo_url', profilePhotoUrl);

    return data;
  }

  // ==========================================================
  // COPY WITH
  // Used to update uploaded image URLs and signup information.
  // ==========================================================

  MobileSignupRequest copyWith({
    String? name,
    String? firstName,
    String? lastName,
    String? email,
    String? dateOfBirth,
    String? mobile,
    String? gender,
    String? state,
    String? district,
    String? designation,
    String? aadharNumber,
    String? panNumber,
    String? aadharImageUrl,
    String? panImageUrl,
    String? relationName,
    String? relationMobile,
    String? address,
    String? profilePhotoUrl,
  }) {
    return MobileSignupRequest(
      name: name ?? this.name,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      mobile: mobile ?? this.mobile,
      gender: gender ?? this.gender,
      state: state ?? this.state,
      district: district ?? this.district,
      designation: designation ?? this.designation,
      aadharNumber: aadharNumber ?? this.aadharNumber,
      panNumber: panNumber ?? this.panNumber,
      aadharImageUrl: aadharImageUrl ?? this.aadharImageUrl,
      panImageUrl: panImageUrl ?? this.panImageUrl,
      relationName: relationName ?? this.relationName,
      relationMobile: relationMobile ?? this.relationMobile,
      address: address ?? this.address,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
    );
  }
}

// ============================================================
// MOBILE OTP RESPONSE
// ============================================================

class MobileOtpResponse {
  final bool success;
  final String message;
  final String mobile;

  const MobileOtpResponse({
    required this.success,
    required this.message,
    required this.mobile,
  });

  factory MobileOtpResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MobileOtpResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
    );
  }
}

// ============================================================
// MOBILE OTP VERIFY REQUEST
// ============================================================

class MobileOtpVerifyRequest {
  final String mobile;
  final String otp;

  const MobileOtpVerifyRequest({
    required this.mobile,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile.trim(),
      'otp': otp.trim(),
    };
  }
}

// ============================================================
// MOBILE LOGIN RESPONSE
// ============================================================

class MobileLoginResponse {
  final bool success;
  final String message;
  final String accessToken;
  final String tokenType;
  final AuthUser user;

  const MobileLoginResponse({
    required this.success,
    required this.message,
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  factory MobileLoginResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final userMap = json['user'];

    return MobileLoginResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      accessToken: json['access_token']?.toString() ?? '',
      tokenType: json['token_type']?.toString() ?? 'bearer',
      user: AuthUser.fromJson(
        userMap is Map
            ? Map<String, dynamic>.from(userMap)
            : <String, dynamic>{},
      ),
    );
  }
}

// ============================================================
// MOBILE SIGNUP RESPONSE
// ============================================================

class MobileSignupResponse {
  final bool success;
  final String message;
  final AuthUser user;
  final String accessToken;
  final String tokenType;

  const MobileSignupResponse({
    required this.success,
    required this.message,
    required this.user,
    required this.accessToken,
    required this.tokenType,
  });

  factory MobileSignupResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final userMap = json['user'];

    return MobileSignupResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      user: AuthUser.fromJson(
        userMap is Map
            ? Map<String, dynamic>.from(userMap)
            : <String, dynamic>{},
      ),
      accessToken: json['access_token']?.toString() ?? '',
      tokenType: json['token_type']?.toString() ?? 'bearer',
    );
  }
}
