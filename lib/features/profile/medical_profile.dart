import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glowing_button.dart';
import '../../core/utils/helpers.dart';

class MedicalProfileScreen
    extends StatefulWidget {

  const MedicalProfileScreen({
    super.key,
  });

  @override
  State<MedicalProfileScreen>
      createState() =>
          _MedicalProfileScreenState();
}

class _MedicalProfileScreenState
    extends State<MedicalProfileScreen> {

  final TextEditingController
      bloodGroupController =
          TextEditingController();

  final TextEditingController
      allergiesController =
          TextEditingController();

  final TextEditingController
      medicalConditionsController =
          TextEditingController();

  final TextEditingController
      medicationsController =
          TextEditingController();

  final TextEditingController
      emergencyNoteController =
          TextEditingController();

  void saveProfile() {

    Helpers.showSnackBar(
      context,
      "Medical profile saved",
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Medical Profile",
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            Container(
              height: 110,
              width: 110,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                gradient: LinearGradient(
                  colors: [
                    AppColors.red,
                    AppColors.glowRed,
                  ],
                ),
              ),

              child: const Icon(
                Icons.medical_services,
                color: Colors.white,
                size: 50,
              ),
            ),

            const SizedBox(height: 30),

            GlassCard(
              child: Column(
                children: [

                  _buildField(
                    controller:
                        bloodGroupController,
                    hint: "Blood Group",
                    icon: Icons.bloodtype,
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    controller:
                        allergiesController,
                    hint: "Allergies",
                    icon: Icons.warning,
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    controller:
                        medicalConditionsController,
                    hint:
                        "Medical Conditions",
                    icon:
                        Icons.health_and_safety,
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    controller:
                        medicationsController,
                    hint:
                        "Current Medications",
                    icon: Icons.medication,
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    controller:
                        emergencyNoteController,
                    hint: "Emergency Notes",
                    icon: Icons.edit_note,
                    maxLines: 4,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            GlowingButton(
              text: "Save Medical Profile",
              onTap: saveProfile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController
        controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {

    return TextField(
      controller: controller,
      maxLines: maxLines,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(
        hintText: hint,

        hintStyle: const TextStyle(
          color: Colors.white38,
        ),

        prefixIcon: Icon(
          icon,
          color: AppColors.red,
        ),

        filled: true,
        fillColor: AppColors.background,

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(18),

          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}