import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  // BACKEND BASE URL
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000'; // Redirects to host computer from Android emulator
    } else {
      return 'http://localhost:5000'; // iOS Simulator or Web fallback
    }
  }

  // APP INFO
  static const String appName = "RoadSoS AI";
  static const String appVersion = "1.0.0";

  // PADDING
  static const double screenPadding = 20.0;
  static const double cardRadius = 24.0;
  static const double buttonRadius = 18.0;

  // ANIMATION
  static const Duration animationDuration =
      Duration(milliseconds: 300);

  // SENSOR THRESHOLDS
  static const double impactThreshold = 30.0; // m/s^2
  static const double rotationThreshold = 5.0; // rad/s
  static const double speedDropThreshold = 40.0; // km/h drop
  static const double inactivityThreshold = 1.0; // m/s^2 variance post-impact

  // SOS TIMERS
  static const int sosCountdownSeconds = 15;
  static const int smsAutoAdvanceSeconds = 15;
  static const int autoCallDelaySeconds = 15;

  // AI
  static const String gemmaModelUrl = "https://tfhub.dev/google/lite-rt/models/gemma-1b-it-cpu-int4/1?lite-format=tflite";

  // MAP DEFAULT LOCATION
  static const double defaultLat = 17.3850;
  static const double defaultLng = 78.4867;

  // EMERGENCY CONTACT LIMIT
  static const int maxEmergencyContacts = 5;

  // SOS MESSAGE
  static const String emergencyMessage =
      " Emergency Alert! I need help. "
      "Please track my live location immediately.";

  // AI ASSISTANT TEXTS
  static const List<String> aiSuggestions = [
    "Call Ambulance",
    "Nearest Hospital",
    "Report Accident",
    "Call Police",
    "Share Location",
  ];

  // SERVICES
  static const List<Map<String, dynamic>> nearbyServices = [
    {
      "title": "City Hospital",
      "icon": Icons.local_hospital,
    },
    {
      "title": "Police Station",
      "icon": Icons.local_police,
    },
    {
      "title": "Fuel Station",
      "icon": Icons.local_gas_station,
    },
    {
      "title": "Rescue Center",
      "icon": Icons.fire_truck,
    },
  ];
}