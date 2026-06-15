import 'dart:async';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class CallService {
  static final CallService _instance = CallService._internal();
  factory CallService() => _instance;
  CallService._internal();

  Timer? _autoCallTimer;

  Future<void> callEmergency(String number) async {
    final Uri telUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      debugPrint("Could not launch call to $number");
    }
  }

  Future<void> call112() => callEmergency('112');
  Future<void> call108() => callEmergency('108');

  Future<void> callTrustedContact() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString('emergency_contacts');
    if (contactsJson != null) {
      try {
        final List<dynamic> contacts = jsonDecode(contactsJson);
        if (contacts.isNotEmpty) {
          String number = contacts[0]['phone'].toString();
          await callEmergency(number);
          return;
        }
      } catch (e) {
        debugPrint("Error parsing contacts for call: $e");
      }
    }
    debugPrint("No trusted contact found to call.");
  }

  // Auto-call mechanism
  Timer autoCallAfterDelay(Duration delay, {required VoidCallback onCallFired}) {
    cancelAutoCall(); // Cancel any existing timer
    _autoCallTimer = Timer(delay, () {
      debugPrint("Auto-calling 112 after delay.");
      call112();
      onCallFired();
    });
    return _autoCallTimer!;
  }

  void cancelAutoCall() {
    if (_autoCallTimer != null && _autoCallTimer!.isActive) {
      _autoCallTimer!.cancel();
      debugPrint("Auto-call cancelled.");
    }
  }
}
