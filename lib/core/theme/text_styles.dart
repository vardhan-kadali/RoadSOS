import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static final heading = GoogleFonts.poppins(
    color: AppColors.white,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  static final subHeading = GoogleFonts.poppins(
    color: AppColors.grey,
    fontSize: 14,
  );

  static final button = GoogleFonts.poppins(
    color: AppColors.white,
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );
}