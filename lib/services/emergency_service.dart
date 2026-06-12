import 'dart:convert';
import 'package:http/http.dart' as http;
import '../features/auth/auth_service.dart';

class EmergencyService {
  static const String baseUrl = 'http://localhost:5000';

  // Trigger emergency on backend
  static Future<bool> triggerEmergency({
    required int riskScore,
    Map<String, dynamic>? lastKnownLocation,
  }) async {
    final token = await AuthService.getToken();
    if (token == null) return false;

    final response = await http.post(
      Uri.parse('$baseUrl/emergency'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'riskScore': riskScore,
        'lastKnownLocation': lastKnownLocation,
        'timestamp': DateTime.now().toIso8601String(),
      }),
    );

    return response.statusCode == 201 || response.statusCode == 200;
  }
}
