import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:shared_preferences/shared_preferences.dart';
import 'connectivity_service.dart';
import 'gemma_service.dart';
import '../core/utils/constants.dart';

class AssistantMessage {
  final String text;
  final bool isAI;
  final DateTime timestamp;
  final bool wasSpoken;

  AssistantMessage({
    required this.text,
    required this.isAI,
    required this.timestamp,
    this.wasSpoken = false,
  });
}

class SafetyAssistantService {
  static final SafetyAssistantService _instance = SafetyAssistantService._internal();
  factory SafetyAssistantService() => _instance;
  SafetyAssistantService._internal();

  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();
  
  bool _isSttInitialized = false;
  Timer? _reassuranceTimer;
  
  final _messagesController = StreamController<AssistantMessage>.broadcast();
  Stream<AssistantMessage> get messagesStream => _messagesController.stream;

  final _listeningController = StreamController<bool>.broadcast();
  Stream<bool> get listeningStream => _listeningController.stream;

  Future<void> init() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0); // Auto-maximize volume
    await _tts.setPitch(1.0);

    _isSttInitialized = await _stt.initialize(
      onError: (val) => debugPrint('STT Error: $val'),
      onStatus: (val) {
        debugPrint('STT Status: $val');
        if (val == 'notListening' || val == 'done') {
          _listeningController.add(false);
        }
      },
    );
  }

  Future<void> speakAndListen(String text) async {
    _addMessage(text, isAI: true, wasSpoken: true);
    await _tts.speak(text);
    
    // Wait roughly for speech to finish before listening.
    // A better way is using flutter_tts setCompletionHandler, 
    // but for simplicity, we'll delay based on text length.
    int delayMs = (text.length * 60) + 1000;
    await Future.delayed(Duration(milliseconds: delayMs));
    
    startListening();
  }

  void startListening() {
    if (!_isSttInitialized) return;
    
    _listeningController.add(true);
    _stt.listen(
      onResult: (val) {
        if (val.hasConfidenceRating && val.confidence > 0.0 && val.recognizedWords.isNotEmpty) {
          if (val.finalResult) {
            String spokenText = val.recognizedWords;
            _addMessage(spokenText, isAI: false, wasSpoken: true);
            processUserMessage(spokenText, severity: "UNKNOWN", riskScore: 0); // Context should be passed in real use
          }
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 10),
        cancelOnError: true,
        partialResults: false,
      ),
    );
  }

  void stopListening() {
    if (_stt.isListening) {
      _stt.stop();
    }
  }

  Future<void> processUserMessage(String message, {required String severity, required int riskScore}) async {
    _addMessage(message, isAI: false); // Ensure it's in the log even if typed
    
    String aiResponse = "";
    
    if (ConnectivityService().currentlyOnline) {
      // Cloud Gemini
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token') ?? '';

        final response = await http.post(
          Uri.parse('${AppConstants.baseUrl}/api/ai/assistant'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'message': message,
            'context': {
              'severity': severity,
              'riskScore': riskScore,
            }
          }),
        );

        if (response.statusCode == 200) {
          aiResponse = jsonDecode(response.body)['data']['text'];
        }
      } catch (e) {
        debugPrint("Cloud Assistant error: $e. Falling back to local.");
      }
    }

    if (aiResponse.isEmpty) {
      // Offline Gemma 3
      String prompt = '''
You are a voice-first emergency medical and safety assistant.
Accident Severity: $severity. Risk Score: $riskScore.
User says: "$message"
Provide a brief, spoken response (1-3 sentences) with clear, actionable first-aid or safety guidance.
''';
      aiResponse = await GemmaService().generateResponse(prompt);
      // Clean up markdown
      aiResponse = aiResponse.replaceAll('```', '').replaceAll('*', '').trim();
    }

    if (aiResponse.isNotEmpty) {
      speakAndListen(aiResponse);
    }
  }

  void startReassuranceLoop(String severity, int riskScore) {
    _reassuranceTimer?.cancel();
    _reassuranceTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (!_stt.isListening) {
        speakAndListen("Help is on the way. Please stay calm. Let me know if your condition changes.");
      }
    });
  }

  void stop() {
    _reassuranceTimer?.cancel();
    _tts.stop();
    stopListening();
  }

  void _addMessage(String text, {required bool isAI, bool wasSpoken = false}) {
    _messagesController.add(AssistantMessage(
      text: text,
      isAI: isAI,
      timestamp: DateTime.now(),
      wasSpoken: wasSpoken,
    ));
  }

  void dispose() {
    stop();
    _messagesController.close();
    _listeningController.close();
  }
}
