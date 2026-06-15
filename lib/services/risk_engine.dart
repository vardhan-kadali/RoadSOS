import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'gemma_service.dart';
import 'sensor_service.dart';

class RiskResult {
  final int score;
  final String severity;
  final List<String> explanations;

  RiskResult({
    required this.score,
    required this.severity,
    required this.explanations,
  });

  factory RiskResult.fromJson(Map<String, dynamic> json) {
    return RiskResult(
      score: json['score'] ?? 0,
      severity: json['severity'] ?? 'UNKNOWN',
      explanations: List<String>.from(json['explanations'] ?? []),
    );
  }
}

class RiskEngine {
  static final RiskEngine _instance = RiskEngine._internal();
  factory RiskEngine() => _instance;
  RiskEngine._internal();

  Future<RiskResult> calculateRisk(SensorSnapshot snapshot) async {
    String prompt = '''
You are an emergency accident detection system. Given this sensor data:
- Impact force: ${snapshot.impactForce.toStringAsFixed(1)} m/s²
- Rotation: ${snapshot.rotationForce.toStringAsFixed(1)} rad/s
- Speed drop: ${snapshot.speedDelta.toStringAsFixed(1)} km/h
- Post-impact inactivity: ${snapshot.inactivitySeconds.toStringAsFixed(1)} seconds

Respond strictly in JSON format with no additional text. Do not wrap in markdown.
Required JSON shape: { "score": 0-100, "severity": "MINOR"|"MODERATE"|"SEVERE"|"CRITICAL", "explanations": ["reason1", "reason2"] }
''';

    try {
      String responseStr = await GemmaService().generateResponse(prompt);
      
      // Clean up markdown if the model hallucinates it
      responseStr = responseStr.replaceAll('```json', '').replaceAll('```', '').trim();
      
      if (responseStr.isEmpty) {
        throw Exception("Empty response from Gemma");
      }

      Map<String, dynamic> jsonMap = jsonDecode(responseStr);
      return RiskResult.fromJson(jsonMap);
    } catch (e) {
      debugPrint("Gemma RiskEngine error: $e. Falling back to physics formula.");
      return _fallbackPhysicsRisk(snapshot);
    }
  }

  RiskResult _fallbackPhysicsRisk(SensorSnapshot snapshot) {
    int score = 0;
    List<String> reasons = [];

    if (snapshot.impactForce > 30) {
      score += 40;
      reasons.add("High impact force detected");
    } else if (snapshot.impactForce > 15) {
      score += 20;
    }

    if (snapshot.rotationForce > 5) {
      score += 25;
      reasons.add("Device rotation indicates possible flip");
    }

    if (snapshot.speedDelta > 40) {
      score += 20;
      reasons.add("Sudden speed drop detected");
    }

    if (snapshot.inactivitySeconds > 5) {
      score += 15;
      reasons.add("Prolonged inactivity after impact");
    }

    score = score > 100 ? 100 : score;

    String severity = "MINOR";
    if (score >= 76) {
      severity = "CRITICAL";
    } else if (score >= 51) {
      severity = "SEVERE";
    } else if (score >= 26) {
      severity = "MODERATE";
    }

    return RiskResult(score: score, severity: severity, explanations: reasons);
  }
}
