// ai_voice_screen.dart
//
// The AI Voice Assistant functionality lives in SafetyAssistantScreen.
// This file is kept for route compatibility — it simply delegates to the
// real implementation so existing Navigator push calls continue to work
// without any changes throughout the codebase.
import 'package:flutter/material.dart';
import '../safety_assistant/safety_assistant_screen.dart';

class AIVoiceScreen extends StatelessWidget {
  const AIVoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Delegate to the fully functional voice-first assistant screen.
    // No riskResult is passed here because this is a manual entry point
    // from the dashboard (not triggered by an accident detection event).
    return const SafetyAssistantScreen();
  }
}