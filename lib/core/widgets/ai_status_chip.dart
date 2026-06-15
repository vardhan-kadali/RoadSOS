import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AIStatusChip extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isActive;

  const AIStatusChip({
    super.key,
    required this.title,
    required this.subtitle,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 14,
            width: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppColors.green
                  : Colors.orange,
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? AppColors.green.withValues(alpha: .7)
                      : Colors.orange.withValues(alpha: .7),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white38,
            size: 18,
          )
        ],
      ),
    );
  }
}
