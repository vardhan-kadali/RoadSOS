import 'package:flutter/material.dart';
import '../safety_assistant/safety_assistant_screen.dart';

class AIVoiceScreen extends StatelessWidget {
  const AIVoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Redirects to the actual functional voice assistant screen
    return const SafetyAssistantScreen();
  }
}