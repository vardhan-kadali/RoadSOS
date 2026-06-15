import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/emergency_banner.dart';
import '../../core/widgets/glowing_button.dart';
import '../../services/sensor_service.dart';
import '../../services/call_service.dart';
import '../accident_detection/sos_countdown_screen.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  bool sosActivated = false;

  void activateSOS() {
    setState(() {
      sosActivated = true;
    });

    // Capture a snapshot of current sensors (or empty if not moving)
    final snapshot = SensorService().getSnapshot();

    Future.delayed(
      const Duration(milliseconds: 500),
      () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => SosCountdownScreen(snapshot: snapshot),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Emergency SOS"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const EmergencyBanner(
              title: "Emergency Mode",
              subtitle: "Instant AI rescue support activated",
              icon: Icons.warning_amber_rounded,
            ),
            const Spacer(),
            GestureDetector(
              onTap: activateSOS,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        sosActivated ? Icons.check : Icons.sos,
                        color: Colors.white,
                        size: 70,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sosActivated ? "ALERT SENT" : "TAP FOR SOS",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),

            // Primary SOS button
            GlowingButton(
              text: "Send Emergency Alert",
              onTap: activateSOS,
            ),
            const SizedBox(height: 24),

            // Emergency call buttons row
            const Row(
              children: [
                Expanded(
                  child: _CallButton(
                    label: "112",
                    sublabel: "National",
                    icon: Icons.phone_in_talk,
                    color: Colors.red,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _CallButton(
                    label: "108",
                    sublabel: "Ambulance",
                    icon: Icons.local_hospital,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _CallButton(
                    label: "Contact",
                    sublabel: "Trusted",
                    icon: Icons.person,
                    color: Colors.blueGrey,
                    isTrustedContact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

/// A compact emergency call button used in the SOS screen.
class _CallButton extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final bool isTrustedContact;

  const _CallButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    this.isTrustedContact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isTrustedContact) {
          CallService().callTrustedContact();
        } else if (label == '112') {
          CallService().call112();
        } else {
          CallService().call108();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.5), width: 1.2),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              sublabel,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}