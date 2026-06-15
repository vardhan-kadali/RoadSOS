import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'sensor_service.dart';
import 'risk_engine.dart';
import 'connectivity_service.dart';
import '../core/utils/constants.dart';
// Note: We need the JWT token, assuming it's stored in SharedPreferences.
import 'package:shared_preferences/shared_preferences.dart';

class AiRiskService {
  static final AiRiskService _instance = AiRiskService._internal();
  factory AiRiskService() => _instance;
  AiRiskService._internal();

  Future<RiskResult> evaluateRisk(SensorSnapshot snapshot) async {
    bool isOnline = ConnectivityService().currentlyOnline;

    if (isOnline) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token') ?? '';

        final response = await http.post(
          Uri.parse('${AppConstants.baseUrl}/api/ai/risk-score'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'impactForce': snapshot.impactForce,
            'rotationForce': snapshot.rotationForce,
            'speedChange': snapshot.speedDelta,
            'inactivityDuration': snapshot.inactivitySeconds,
          }),
        );

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body)['data'];
          return RiskResult.fromJson(responseData);
        } else {
          debugPrint("Cloud risk score failed: ${response.statusCode}");
        }
      } catch (e) {
        debugPrint("Error calling cloud risk score API: $e");
      }
    }

    // Fallback to offline Gemma 3 Risk Engine
    debugPrint("Using on-device Gemma 3 for risk scoring.");
    return await RiskEngine().calculateRisk(snapshot);
  }
}
