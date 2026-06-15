import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';

import 'rescue_escalation.dart';

class EmergencyTrackingScreen
    extends StatefulWidget {

  const EmergencyTrackingScreen({
    super.key,
  });

  @override
  State<EmergencyTrackingScreen>
      createState() =>
          _EmergencyTrackingScreenState();
}

class _EmergencyTrackingScreenState
    extends State<EmergencyTrackingScreen> {

  int rescueTime = 12;

  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(seconds: 5),
      () {
        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const RescueEscalationScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Live Emergency Tracking",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            const SizedBox(height: 20),

            Container(
              height: 260,
              width: double.infinity,

              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(24),

                image: const DecorationImage(
                  image: AssetImage(
                    "assets/images/map_dark.png",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 24),

            GlassCard(
              child: Column(
                children: [

                  _trackingTile(
                    icon: Icons.location_on,
                    title: "Live GPS Shared",
                    subtitle:
                        "Emergency contacts notified",
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _trackingTile(
                    icon: Icons.local_hospital,
                    title: "Ambulance Assigned",
                    subtitle:
                        "ETA: $rescueTime minutes",
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _trackingTile(
                    icon: Icons.support_agent,
                    title: "AI Rescue Assistant",
                    subtitle:
                        "Monitoring your safety",
                  ),
                ],
              ),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: AppColors.red
                    .withValues(alpha: .15),

                borderRadius:
                    BorderRadius.circular(22),

                border: Border.all(
                  color: AppColors.red,
                ),
              ),

              child: const Row(
                children: [

                  Icon(
                    Icons.emergency,
                    color: AppColors.red,
                  ),

                  SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      "Stay calm. Rescue team is on the way.",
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

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _trackingTile({
    required IconData icon,
    required String title,
    required String subtitle,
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

      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Colors.white60,
        ),
      ),
    );
  }
}
