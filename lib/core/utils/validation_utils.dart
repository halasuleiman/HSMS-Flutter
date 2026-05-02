import 'dart:ui';

class ValidationHelper {
  static bool isNullOrEmpty(String? value) {
    return value == null || value.isEmpty;
  }

  static bool hasMinLength(String value, int minLength) {
    return value.length >= minLength;
  }

  static bool containsUppercase(String value) {
    return RegExp(r'[A-Z]').hasMatch(value);
  }

  static bool containsDigit(String value) {
    return RegExp(r'[0-9]').hasMatch(value);
  }

  static bool containsSpecialCharacter(String value) {
    return RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value);
  }

  static int calculatePasswordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) strength++;
    if (containsUppercase(password)) strength++;
    if (containsDigit(password)) strength++;
    if (containsSpecialCharacter(password)) strength++;
    return strength;
  }

  static String getStrengthLabel(int strength) {
    switch (strength) {
      case 1: return 'Weak';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Strong';
      default: return 'Enter password';
    }
  }

  static Color getStrengthColor(int strength) {
    switch (strength) {
      case 1: return const Color(0xFFEF4444);
      case 2: return const Color(0xFFF59E0B);
      case 3: return const Color(0xFF3BC1A8);
      case 4: return const Color(0xFF10B981);
      default: return const Color(0xFF6B7280);
    }
  }
}