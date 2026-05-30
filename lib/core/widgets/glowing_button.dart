import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/text_styles.dart';

class GlowingButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const GlowingButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [
              AppColors.red,
              AppColors.glowRed,
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.red,
              blurRadius: 20,
              spreadRadius: 1,
            )
          ],
        ),
        child: Center(
          child: Text(text, style: AppTextStyles.button),
        ),
      ),
    );
  }
}