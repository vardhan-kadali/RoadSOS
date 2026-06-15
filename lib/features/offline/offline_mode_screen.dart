import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../services/sms_service.dart';
import '../../services/call_service.dart';
import '../../services/database_service.dart';
import '../../core/utils/constants.dart';

class OfflineModeScreen extends StatefulWidget {
  const OfflineModeScreen({super.key});

  @override
  State<OfflineModeScreen> createState() => _OfflineModeScreenState();
}

class _OfflineModeScreenState extends State<OfflineModeScreen> {
  int _pendingCount = 0;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _loadPendingCount();
    _loadGpsLocation();
  }

  Future<void> _loadPendingCount() async {
    final pending = await DatabaseService().getPendingIncidents();
    if (mounted) {
      setState(() {
        _pendingCount = pending.length;
      });
    }
  }

  Future<void> _loadGpsLocation() async {
    try {
      Position? pos = await Geolocator.getLastKnownPosition();
      // Try a quick current-position fix (5s timeout)
      pos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 5),
      );
      if (mounted && pos != null) {
        setState(() {
          _lat = pos!.latitude;
          _lng = pos.longitude;
        });
      }
    } catch (_) {
      // GPS unavailable offline — keep null
    }
  }

  Future<void> _openMapLink() async {
    final lat = _lat ?? AppConstants.defaultLat;
    final lng = _lng ?? AppConstants.defaultLng;
    final uri = Uri.parse('https://maps.google.com/?q=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Offline Emergency"),
        backgroundColor: Colors.orange[900],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.wifi_off, color: Colors.orange, size: 64),
            const SizedBox(height: 16),
            const Text(
              "No Internet Connection",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "You have $_pendingCount incident(s) waiting to sync. "
              "You can still use SMS and phone calls to reach help.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 16),

            // GPS location card
            GestureDetector(
              onTap: _openMapLink,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    Icon(
                      _lat != null ? Icons.location_on : Icons.location_searching,
                      color: _lat != null ? Colors.greenAccent : Colors.white38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _lat != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Last Known Location (tap to open map)",
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                                Text(
                                  "${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}",
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.greenAccent,
                                  ),
                                ),
                              ],
                            )
                          : const Text(
                              "Locating… (GPS may be unavailable offline)",
                              style: TextStyle(color: Colors.white54, fontSize: 13),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.message, color: Colors.white),
              label: const Text("Send Emergency SMS", style: TextStyle(color: Colors.white, fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                SmsService().sendEmergencySms(
                  lat: _lat ?? AppConstants.defaultLat,
                  lng: _lng ?? AppConstants.defaultLng,
                  riskScore: 100,
                  severity: 'CRITICAL',
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.phone, color: Colors.white),
              label: const Text("Call 112 (National)", style: TextStyle(color: Colors.white, fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => CallService().call112(),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.medical_services, color: Colors.white),
              label: const Text("Call 108 (Ambulance)", style: TextStyle(color: Colors.white, fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => CallService().call108(),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.person, color: Colors.white),
              label: const Text("Call Trusted Contact", style: TextStyle(color: Colors.white, fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => CallService().callTrustedContact(),
            ),
          ],
        ),
      ),
    );
  }
}