import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';

class GemmaService {
  static final GemmaService _instance = GemmaService._internal();
  factory GemmaService() => _instance;
  GemmaService._internal();

  bool _isInitialized = false;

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
          .install(onProgress: onProgress);
      debugPrint("Model installed successfully.");
    } catch (e) {
      debugPrint("Error installing Gemma model: $e");
    }
  }

  Future<String> generateResponse(String prompt) async {
    try {
      final session = await FlutterGemma.openSession();
      final response = await session.generateResponse(prompt);
      session.close();
      return response ?? "";
    } catch (e) {
      debugPrint("Error generating response from Gemma: $e");
      return "";
    }
  }
}
