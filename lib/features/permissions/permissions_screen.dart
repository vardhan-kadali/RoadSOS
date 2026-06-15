import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glowing_button.dart';
import '../../core/utils/helpers.dart';

import '../dashboard/home_dashboard.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() =>
      _PermissionsScreenState();
}

class _PermissionsScreenState
    extends State<PermissionsScreen> {

  bool locationGranted = false;
  bool microphoneGranted = false;
  bool notificationGranted = false;

  // REQUEST LOCATION
  Future<void> requestLocation() async {

    PermissionStatus status =
        await Permission.location.request();

    if (!mounted) return;

    setState(() {
      locationGranted = status.isGranted;
    });

    if (!status.isGranted) {
      if (!context.mounted) return;
      Helpers.showSnackBar(
        context,
        "Location permission denied",
      );
    }
  }

  // REQUEST MICROPHONE
  Future<void> requestMicrophone() async {

    PermissionStatus status =
        await Permission.microphone.request();

    if (!mounted) return;

    setState(() {
      microphoneGranted = status.isGranted;
    });

    if (!status.isGranted) {
      if (!context.mounted) return;
      Helpers.showSnackBar(
        context,
        "Microphone permission denied",
      );
    }
  }

  // REQUEST NOTIFICATION
  Future<void> requestNotification() async {

    PermissionStatus status =
        await Permission.notification.request();

    if (!mounted) return;

    setState(() {
      notificationGranted = status.isGranted;
    });

    if (!status.isGranted) {
      if (!context.mounted) return;
      Helpers.showSnackBar(
        context,
        "Notification permission denied",
      );
    }
  }

  bool get allPermissionsGranted =>
      locationGranted &&
      microphoneGranted &&
      notificationGranted;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              const SizedBox(height: 40),

              const Text(
                "Permissions Required",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                "RoadSoS AI needs these permissions "
                "to provide emergency support "
                "and AI assistance.",
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              _permissionTile(
                icon: Icons.location_on,
                title: "Location Access",
                subtitle:
                    "Used for live tracking & SOS",
                isGranted: locationGranted,
                onTap: requestLocation,
              ),

              const SizedBox(height: 20),

              _permissionTile(
                icon: Icons.mic,
                title: "Microphone Access",
                subtitle:
                    "Used for AI voice assistant",
                isGranted: microphoneGranted,
                onTap: requestMicrophone,
              ),

              const SizedBox(height: 20),

              _permissionTile(
                icon: Icons.notifications,
                title: "Notifications",
                subtitle:
                    "Receive emergency alerts",
                isGranted: notificationGranted,
                onTap: requestNotification,
              ),

              const Spacer(),

              GlowingButton(
                text: allPermissionsGranted
                    ? "Continue"
                    : "Grant Permissions",

                onTap: () async {

                  if (!locationGranted) {
                    await requestLocation();
                  }

                  if (!microphoneGranted) {
                    await requestMicrophone();
                  }

                  if (!notificationGranted) {
                    await requestNotification();
                  }

                  if (!mounted) return;

                  if (allPermissionsGranted) {
                    if (!context.mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const HomeDashboard(),
                      ),
                    );
                  }
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onTap,
  }) {

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: isGranted
              ? AppColors.green
              : Colors.white10,
        ),
      ),

      child: Row(
        children: [

          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              color: isGranted
                  ? AppColors.green.withValues(alpha: .2)
                  : AppColors.red.withValues(alpha: .2),
            ),

            child: Icon(
              icon,
              color: isGranted
                  ? AppColors.green
                  : AppColors.red,
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          ElevatedButton(
            onPressed: onTap,

            style: ElevatedButton.styleFrom(
              backgroundColor: isGranted
                  ? AppColors.green
                  : AppColors.red,

              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(14),
              ),
            ),

            child: Text(
              isGranted ? "Granted" : "Allow",
            ),
          )
        ],
      ),
    );
  }
}
