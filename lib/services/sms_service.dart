import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class SmsService {
  static final SmsService _instance = SmsService._internal();
  factory SmsService() => _instance;
  SmsService._internal();

  Future<List<String>> _getEmergencyNumbers() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString('emergency_contacts');
    if (contactsJson == null) return [];
    
    try {
      final List<dynamic> contacts = jsonDecode(contactsJson);
      return contacts.map((c) => c['phone'].toString()).toList();
    } catch (e) {
      debugPrint("Error parsing contacts: $e");
      return [];
    }
  }

  Future<void> sendEmergencySms({
    required double lat,
    required double lng,
    required int riskScore,
    required String severity,
  }) async {
    List<String> numbers = await _getEmergencyNumbers();
    if (numbers.isEmpty) {
      debugPrint("No emergency numbers found to SMS");
      return;
    }

    String mapUrl = "https://maps.google.com/?q=$lat,$lng";
    String time = DateTime.now().toString().substring(0, 16);

    String message = '''
🚨 RoadSOS Emergency Alert

Possible accident detected.
Risk Score: $riskScore% | Severity: $severity

Location: $mapUrl
Time: $time

Please respond immediately.
''';

    // Combine numbers with comma separator (works on most Androids)
    String recipients = numbers.join(',');
    
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: recipients,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      debugPrint("Could not launch SMS intent.");
    }
  }
}
