import 'package:flutter/material.dart';

class AppConstants {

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