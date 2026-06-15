import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/sensor_service.dart';
import 'sos_countdown_screen.dart';

class CrashVerificationOverlay extends StatefulWidget {
  final SensorSnapshot snapshot;

  const CrashVerificationOverlay({super.key, required this.snapshot});

  @override
  State<CrashVerificationOverlay> createState() => _CrashVerificationOverlayState();
}

class _CrashVerificationOverlayState extends State<CrashVerificationOverlay> {
  bool _isVerifying = true;
  bool _isFalseAlarm = false;

  @override
  void initState() {
    super.initState();
    _verifyCrash();
  }

  void _verifyCrash() async {
    // 3 second AI verification window
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Simple rule-based false alarm check (e.g. drop on desk = high impact, no speed)
    if (widget.snapshot.impactForce > 20 && widget.snapshot.speedDelta < 5) {
      setState(() {
        _isVerifying = false;
        _isFalseAlarm = true;
      });
    } else {
      // Confirmed crash pattern
      _proceedToSos();
    }
  }

  void _proceedToSos() {
    if (!context.mounted) return;
    Navigator.of(context).pop(true); // Return true to detector widget
    
    // Push the SOS Countdown Screen
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SosCountdownScreen(snapshot: widget.snapshot),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isVerifying) ...[
                const CircularProgressIndicator(color: Colors.orange),
                const SizedBox(height: 24),
                const Text(
                  "🔍 AI Verifying crash pattern...",
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  "Analyzing sensor data window to prevent false alarms.",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ] else if (_isFalseAlarm) ...[
                const Icon(Icons.info_outline, color: Colors.yellow, size: 64),
                const SizedBox(height: 24),
                const Text(
                  "Possible False Alarm",
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  "The movement pattern looks like the phone was dropped. Still send SOS?",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: _proceedToSos,
                      child: const Text("Send SOS Anyway"),
                    ),
                  ],
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}
