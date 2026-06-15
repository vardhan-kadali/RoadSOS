import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glowing_button.dart';

class AccidentDetectionPopup
    extends StatelessWidget {

  const AccidentDetectionPopup({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Dialog(
      backgroundColor: Colors.transparent,

      child: Container(
        padding: const EdgeInsets.all(24),

        decoration: BoxDecoration(
          color: AppColors.card,

          borderRadius:
              BorderRadius.circular(30),

          border: Border.all(
            color: AppColors.red,
          ),

          boxShadow: const [
            BoxShadow(
              color: AppColors.red,
              blurRadius: 30,
              spreadRadius: 3,
            ),
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [

            Container(
              height: 90,
              width: 90,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color:
                    AppColors.red.withValues(alpha: .2),
              ),

              child: const Icon(
                Icons.car_crash,
                color: AppColors.red,
                size: 50,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Accident Detected!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            const Text(
              "We detected a possible accident. "
              "Do you need emergency help?",
              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.white60,
                fontSize: 15,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            GlowingButton(
              text: "SEND SOS",
              onTap: () {

                Navigator.pop(context);

              },
            ),

            const SizedBox(height: 14),

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                "I'm Safe",
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
} 