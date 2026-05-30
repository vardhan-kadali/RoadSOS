import 'package:flutter/material.dart';
import 'package:avatar_glow/avatar_glow.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/ai_status_chip.dart';
import '../../core/utils/helpers.dart';

class AIVoiceScreen extends StatefulWidget {
  const AIVoiceScreen({super.key});

  @override
  State<AIVoiceScreen> createState() =>
      _AIVoiceScreenState();
}

class _AIVoiceScreenState
    extends State<AIVoiceScreen> {

  bool isListening = false;

  String aiText =
      "Tap the microphone to start speaking";

  void toggleListening() {

    setState(() {
      isListening = !isListening;
    });

    if (isListening) {

      setState(() {
        aiText =
            "Listening... Tell me your emergency";
      });

      Future.delayed(
        const Duration(seconds: 3),
        () {

          setState(() {
            aiText =
                "Nearest hospital found 1.2 km away";
          });

          Helpers.showSnackBar(
            context,
            "AI processed your request",
          );
        },
      );

    } else {

      setState(() {
        aiText =
            "Tap the microphone to start speaking";
      });
    }
  }

  void handleQuickAction(String actionType) {
    setState(() {
      aiText = "Processing $actionType request...";
    });

    Future.delayed(
      const Duration(seconds: 2),
      () {
        String responseMessage = '';
        
        switch (actionType) {
          case 'Hospital':
            responseMessage = 'Nearest hospital: Apollo Hospital, 1.2 km away';
            break;
          case 'Police':
            responseMessage = 'Alerting nearest police station - 0.8 km away';
            break;
          case 'Share GPS':
            responseMessage = 'GPS location shared with emergency services';
            break;
          case 'Accident':
            responseMessage = 'Accident alert sent to authorities';
            break;
          default:
            responseMessage = 'Request processed';
        }

        setState(() {
          aiText = responseMessage;
        });

        Helpers.showSnackBar(
          context,
          "✓ $actionType request completed",
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "AI Voice Assistant",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [

              const SizedBox(height: 20),

              const AIStatusChip(
                title: "AI Assistant Active",
                subtitle:
                    "Voice emergency support enabled",
                isActive: true,
              ),

              const SizedBox(height: 40),

              GlassCard(
                child: Column(
                  children: [

                    const SizedBox(height: 20),

                    AvatarGlow(
                      animate: isListening,
                      glowColor: AppColors.red,

                      child: GestureDetector(
                        onTap: toggleListening,

                        child: Container(
                          height: 130,
                          width: 130,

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
                                blurRadius: 30,
                                spreadRadius: 5,
                              )
                            ],
                          ),

                          child: Icon(
                            isListening
                                ? Icons.mic
                                : Icons.mic_none,

                            color: Colors.white,
                            size: 55,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    Text(
                      isListening
                          ? "Listening..."
                          : "AI Assistant Ready",

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      aiText,
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Row(
                children: [

                  Expanded(
                    child: _quickAction(
                      icon: Icons.local_hospital,
                      title: "Hospital",
                      onTap: () => handleQuickAction('Hospital'),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: _quickAction(
                      icon: Icons.local_police,
                      title: "Police",
                      onTap: () => handleQuickAction('Police'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [

                  Expanded(
                    child: _quickAction(
                      icon: Icons.share_location,
                      title: "Share GPS",
                      onTap: () => handleQuickAction('Share GPS'),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: _quickAction(
                      icon: Icons.warning_amber,
                      title: "Accident",
                      onTap: () => handleQuickAction('Accident'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Column(
          children: [

            Icon(
              icon,
              color: AppColors.red,
              size: 36,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
      ),
    );
  }
}