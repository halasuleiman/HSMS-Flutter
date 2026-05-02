class AuthUser {
  const AuthUser({
    required this.userId,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.address,
    this.patientUserId,
    this.role,
  });

  final String userId;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String? patientUserId;
  final String? role;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: (json['userId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      address: json['address']?.toString(),
      patientUserId: json['patientUserId']?.toString(),
      role: json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'patientUserId': patientUserId,
      'role': role,
    };
  }
}
