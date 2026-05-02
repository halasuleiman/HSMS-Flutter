import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ToastMessage {
  static void showSuccess(BuildContext context, String message) {
    _showToast(context, message, AppColors.success);
  }

  static void showError(BuildContext context, String message) {
    _showToast(context, message, AppColors.error);
  }

  static void showWarning(BuildContext context, String message) {
    _showToast(context, message, AppColors.warning);
  }

  static void showInfo(BuildContext context, String message) {
    _showToast(context, message, AppColors.info);
  }

  static void _showToast(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}