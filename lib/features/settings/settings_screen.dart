import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {

  const SettingsScreen({
    super.key,
  });

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {

  bool darkMode = true;
  bool aiVoice = true;
  bool liveTracking = true;
  bool notifications = true;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Settings",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            GlassCard(
              child: Column(
                children: [

                  _switchTile(
                    title: "Dark Mode",
                    subtitle:
                        "Enable futuristic dark UI",
                    value: darkMode,

                    onChanged: (value) {
                      setState(() {
                        darkMode = value;
                      });
                    },
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _switchTile(
                    title:
                        "AI Voice Assistant",
                    subtitle:
                        "Enable voice emergency AI",
                    value: aiVoice,

                    onChanged: (value) {
                      setState(() {
                        aiVoice = value;
                      });
                    },
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _switchTile(
                    title:
                        "Live Location Tracking",
                    subtitle:
                        "Share live GPS in SOS",
                    value: liveTracking,

                    onChanged: (value) {
                      setState(() {
                        liveTracking = value;
                      });
                    },
                  ),

                  const Divider(
                    color: Colors.white10,
                  ),

                  _switchTile(
                    title:
                        "Push Notifications",
                    subtitle:
                        "Receive emergency alerts",
                    value: notifications,

                    onChanged: (value) {
                      setState(() {
                        notifications = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            GlassCard(
              child: ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),

                title: const Text(
                  "Logout",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white38,
                  size: 18,
                ),

                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {

    return SwitchListTile(
      value: value,
      activeThumbColor: AppColors.red,

      onChanged: onChanged,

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
