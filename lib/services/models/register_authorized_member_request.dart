import 'package:intl/intl.dart';

class RegisterAuthorizedMemberRequest {
  const RegisterAuthorizedMemberRequest({
    required this.name,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.address,
    this.dateOfBirth,
  });

  final String name;
  final String email;
  final String password;
  final String? phoneNumber;
  final String? address;
  final DateTime? dateOfBirth;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
      'address': address,
      'dateOfBirth': dateOfBirth == null
          ? null
          : DateFormat('yyyy-MM-dd').format(dateOfBirth!),
    };
  }
}
