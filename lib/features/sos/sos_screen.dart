import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/emergency_banner.dart';
import '../../core/widgets/glowing_button.dart';

import 'emergency_tracking.dart';
import '../../services/emergency_service.dart';
import '../../services/location_service.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() =>
      _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {

  bool sosActivated = false;

  void activateSOS() {
    setState(() {
      sosActivated = true;
    });

    // Try to send emergency to backend, include last known location when possible
    () async {
      try {
        final pos = await LocationService.getCurrentLocation();

        await EmergencyService.triggerEmergency(
          riskScore: 10,
          lastKnownLocation: {
            'latitude': pos.latitude,
            'longitude': pos.longitude,
          },
        );
      } catch (e) {
        // ignore errors; still navigate to tracking screen
      }

      Future.delayed(
        const Duration(seconds: 2),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EmergencyTrackingScreen(),
            ),
          );
        },
      );
    }();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Emergency SOS",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            const SizedBox(height: 20),

            const EmergencyBanner(
              title: "Emergency Mode",
              subtitle:
                  "Instant AI rescue support activated",
              icon: Icons.warning_amber_rounded,
            ),

            const Spacer(),

            GestureDetector(
              onTap: activateSOS,

              child: AnimatedContainer(
                duration:
                    const Duration(milliseconds: 400),

                height: sosActivated ? 260 : 230,
                width: sosActivated ? 260 : 230,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: LinearGradient(
                    colors: [
                      AppColors.red,
                      AppColors.glowRed,
                    ],
                  ),

                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.red,
                      blurRadius: 50,
                      spreadRadius: 8,
                    ),
                  ],
                ),

                child: Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [

                      Icon(
                        sosActivated
                            ? Icons.check
                            : Icons.sos,

                        color: Colors.white,
                        size: 70,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        sosActivated
                            ? "ALERT SENT"
                            : "TAP FOR SOS",

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            GlowingButton(
              text: "Send Emergency Alert",
              onTap: activateSOS,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}