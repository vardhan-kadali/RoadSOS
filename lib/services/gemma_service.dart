import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma/core/message.dart';
import 'package:flutter/foundation.dart';
import '../core/utils/constants.dart';

class GemmaService {
  static final GemmaService _instance = GemmaService._internal();
  factory GemmaService() => _instance;
  GemmaService._internal();

  bool _isInitialized = false;
  InferenceModelSession? _session;

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await FlutterGemma.initialize();
      _isInitialized = true;
      debugPrint("FlutterGemma initialized successfully.");
    } catch (e) {
      debugPrint("Error initializing FlutterGemma: $e");
    }
  }

  Future<void> installModelIfNeeded(Function(int) onProgress) async {
    try {
      // flutter_gemma v0.16.5 API
      await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
          .fromNetwork(AppConstants.gemmaModelUrl)
          .withProgress(onProgress)
          .install();
      debugPrint("Model installed successfully.");
    } catch (e) {
      debugPrint("Error installing Gemma model: $e");
    }
  }

  /// Returns the persistent chat session, opening it if necessary.
  Future<InferenceModelSession> _getSession() async {
    if (_session == null) {
      await init();
      final model = await FlutterGemma.getActiveModel(maxTokens: 1024);
      _session = await model.createSession();
    }
    return _session!;
  }

  /// Generates a response for [prompt] using the persistent on-device session.
  /// Both RiskEngine and SafetyAssistantService call this — one model load, shared session.
  Future<String> generateResponse(String prompt) async {
    try {
      final session = await _getSession();
      await session.addQueryChunk(Message(text: prompt, isUser: true));
      final response = await session.getResponse();
      return response;
    } catch (e) {
      debugPrint("Error generating response from Gemma: $e");
      // Session may have become stale — reset and retry once
      _session = null;
      try {
        final session = await _getSession();
        await session.addQueryChunk(Message(text: prompt, isUser: true));
        final response = await session.getResponse();
        return response;
      } catch (retryErr) {
        debugPrint("Gemma retry also failed: $retryErr");
        return "";
      }
    }
  }

  /// Closes the persistent session and releases model resources.
  void dispose() {
    _session?.close();
    _session = null;
    _isInitialized = false;
    debugPrint("GemmaService disposed.");
  }
}
