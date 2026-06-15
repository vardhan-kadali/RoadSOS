import 'package:flutter/material.dart';
import 'package:avatar_glow/avatar_glow.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../services/safety_assistant_service.dart';
import '../../services/risk_engine.dart';

class SafetyAssistantScreen extends StatefulWidget {
  /// Optional: pass the AI risk result from the SOS flow for richer context.
  final RiskResult? riskResult;

  const SafetyAssistantScreen({super.key, this.riskResult});

  @override
  State<SafetyAssistantScreen> createState() => _SafetyAssistantScreenState();
}

class _SafetyAssistantScreenState extends State<SafetyAssistantScreen> {
  final _service = SafetyAssistantService();
  bool _isListening = false;
  List<AssistantMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await _service.init();
    
    _service.listeningStream.listen((listening) {
      if (mounted) setState(() => _isListening = listening);
    });

    _service.messagesStream.listen((msg) {
      if (mounted) setState(() => _messages.add(msg));
    });

    // Use real severity/score from the accident detection if available
    final severity = widget.riskResult?.severity ?? 'CRITICAL';
    final score = widget.riskResult?.score ?? 100;

    // Start with initial spoken guidance
    _service.speakAndListen(
      "I have detected an accident and help is on the way. "
      "Risk level: $severity. Are you injured? Say yes or no.",
    );
    _service.startReassuranceLoop(severity, score);
  }

  @override
  void dispose() {
    _service.stop();
    super.dispose();
  }

  void _handleQuickAction(String text) {
    final severity = widget.riskResult?.severity ?? 'CRITICAL';
    final score = widget.riskResult?.score ?? 100;
    _service.processUserMessage(text, severity: severity, riskScore: score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("AI Safety Assistant", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.red.withOpacity(0.2),
              width: double.infinity,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.airport_shuttle, color: Colors.redAccent),
                  SizedBox(width: 8),
                  Text("🚑 Help is on the way", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                reverse: false, // In a real chat app we might reverse, but keeping simple
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return Align(
                    alignment: msg.isAI ? Alignment.centerLeft : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: msg.isAI ? Colors.grey[800] : AppColors.red.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      child: Text(
                        msg.text,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Voice Interaction Area
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: AvatarGlow(
                animate: _isListening,
                glowColor: AppColors.red,
                child: GestureDetector(
                  onTap: () {
                    if (_isListening) {
                      _service.stopListening();
                    } else {
                      _service.startListening();
                    }
                  },
                  child: Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.red, AppColors.glowRed],
                      ),
                      boxShadow: const [
                        BoxShadow(color: AppColors.red, blurRadius: 20, spreadRadius: 2)
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),
            ),
            
            // Quick Actions
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _quickActionBtn("I'm bleeding 🩸"),
                    _quickActionBtn("I can't move 🚫"),
                    _quickActionBtn("Someone else is hurt 👥"),
                    _quickActionBtn("I'm okay ✅"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionBtn(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(text, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[800],
        onPressed: () => _handleQuickAction(text),
      ),
    );
  }
}
