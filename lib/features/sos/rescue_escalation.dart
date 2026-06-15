import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/emergency_banner.dart';
import '../../core/widgets/glass_card.dart';

class RescueEscalationScreen
    extends StatelessWidget {

  const RescueEscalationScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Rescue Escalation",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            const SizedBox(height: 20),

            const EmergencyBanner(
              title: "High Priority Rescue",
              subtitle:
                  "Authorities and rescue teams alerted",
              icon: Icons.local_police,
            ),

            const SizedBox(height: 30),

            GlassCard(
              child: Column(
                children: [

                  _statusTile(
                    title: "Police Station",
                    status: "Alerted",
                    icon: Icons.local_police,
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _statusTile(
                    title: "Nearest Hospital",
                    status: "Ambulance Dispatched",
                    icon: Icons.local_hospital,
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _statusTile(
                    title: "Emergency Contacts",
                    status: "Location Shared",
                    icon: Icons.people,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(22),

                color:
                    AppColors.green.withValues(alpha: .15),

                border: Border.all(
                  color: AppColors.green,
                ),
              ),

              child: const Row(
                children: [

                  Icon(
                    Icons.check_circle,
                    color: AppColors.green,
                  ),

                  SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      "Your rescue request has been escalated successfully.",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusTile({
    required String title,
    required String status,
    required IconData icon,
  }) {

    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: CircleAvatar(
        backgroundColor:
            AppColors.red.withValues(alpha: .15),

        child: Icon(
          icon,
          color: AppColors.red,
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),

      trailing: Text(
        status,
        style: const TextStyle(
          color: AppColors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}