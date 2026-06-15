import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Helpers {

  // SHOW SNACKBAR
  static void showSnackBar(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.card,
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // SHOW LOADER
  static void showLoader(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.red,
          ),
        );
      },
    );
  }

  // CLOSE LOADER
  static void closeLoader(BuildContext context) {
    Navigator.pop(context);
  }

  // FORMAT DISTANCE
  static String formatDistance(double km) {
    return "${km.toStringAsFixed(1)} km";
  }

  // FORMAT TIME
  static String formatTime(int minutes) {
    return "$minutes mins";
  }

  // VALIDATE EMAIL
  static bool isValidEmail(String email) {
    return RegExp(
      r'^[^@]+@[^@]+\.[^@]+',
    ).hasMatch(email);
  }

  // VALIDATE PHONE
  static bool isValidPhone(String phone) {
    return phone.length >= 10;
  }

  // SPACE HEIGHT
  static SizedBox verticalSpace(double height) {
    return SizedBox(height: height);
  }

  // SPACE WIDTH
  static SizedBox horizontalSpace(double width) {
    return SizedBox(width: width);
  }
}