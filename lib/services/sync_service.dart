import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';
import 'connectivity_service.dart';
import '../core/utils/constants.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  
  SyncService._internal() {
    // Listen for connectivity restored events to trigger sync
    ConnectivityService().isOnline.listen((isOnline) {
      if (isOnline) {
        syncPending();
      }
    });
  }

  Future<void> syncPending() async {
    if (!ConnectivityService().currentlyOnline) return;

    try {
      final db = DatabaseService();
      final pending = await db.getPendingIncidents();

      if (pending.isEmpty) return;
      debugPrint("Found ${pending.length} pending offline incidents. Syncing...");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return; // User not logged in

      int syncedCount = 0;

      for (var incident in pending) {
        final payload = {
          "riskScore": incident['risk_score'],
          "severity": incident['severity'],
          "lastKnownLocation": {
            "latitude": incident['latitude'],
            "longitude": incident['longitude']
          },
          "timestamp": incident['timestamp'],
          "sensorData": {
            "impactForce": incident['impact_force'],
            "rotationForce": incident['rotation_force'],
            "speedChange": incident['speed_change'],
            "inactivityDuration": incident['inactivity_duration']
          },
          "explanations": incident['explanations'] != null 
              ? List<String>.from(jsonDecode(incident['explanations'])) 
              : [],
          "aiSource": incident['ai_source'],
          "syncedFromOffline": true
        };

        final response = await http.post(
          Uri.parse('${AppConstants.baseUrl}/api/emergency'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(payload),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          await db.markSynced(incident['id']);
          syncedCount++;
        } else {
          debugPrint("Failed to sync incident ${incident['id']}: ${response.statusCode}");
        }
      }

      if (syncedCount > 0) {
        debugPrint("Successfully synced $syncedCount offline incidents.");
        // We could use a global scaffold messenger or event bus to show a snackbar here, 
        // but for a service, logging is sufficient.
      }

    } catch (e) {
      debugPrint("Error syncing pending incidents: $e");
    }
  }
}
