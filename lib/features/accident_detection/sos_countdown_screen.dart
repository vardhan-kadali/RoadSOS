import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/sensor_service.dart';
import '../../services/ai_risk_service.dart';
import '../../services/risk_engine.dart';
import '../../services/sms_service.dart';
import '../../services/database_service.dart';
import '../../core/utils/constants.dart';
import '../safety_assistant/safety_assistant_screen.dart';
import 'ai_explanation_card.dart';
import 'emergency_call_sheet.dart';

class SosCountdownScreen extends StatefulWidget {
  final SensorSnapshot snapshot;

  const SosCountdownScreen({super.key, required this.snapshot});

  @override
  State<SosCountdownScreen> createState() => _SosCountdownScreenState();
}

class _SosCountdownScreenState extends State<SosCountdownScreen> {
  int _timeLeft = AppConstants.sosCountdownSeconds;
  Timer? _timer;
  RiskResult? _riskResult;
  bool _isProcessing = true;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _fetchRiskScoreAndLocation();
  }

  Future<void> _fetchRiskScoreAndLocation() async {
    // Start countdown immediately so user isn't waiting
    _startTimer();

    // Fetch live GPS position and AI risk score concurrently
    final results = await Future.wait([
      AiRiskService().evaluateRisk(widget.snapshot),
      _getLivePosition(),
    ]);

    if (mounted) {
      setState(() {
        _riskResult = results[0] as RiskResult;
        _currentPosition = results[1] as Position?;
        _isProcessing = false;
      });
    }
  }

  Future<Position?> _getLivePosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      // Fall back to last known position if live fix times out
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          timer.cancel();
          _executeSosFlow();
        }
      });
    });
  }

  void _cancelSos() {
    _timer?.cancel();
    _saveIncident(isFalseAlarm: true);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _executeSosFlow() async {
    _timer?.cancel();

    // 1. Save incident to SQLite with real GPS
    await _saveIncident(isFalseAlarm: false);

    // 2. Open native SMS app pre-filled with live GPS link
    final double lat = _currentPosition?.latitude ?? AppConstants.defaultLat;
    final double lng = _currentPosition?.longitude ?? AppConstants.defaultLng;

    await SmsService().sendEmergencySms(
      lat: lat,
      lng: lng,
      riskScore: _riskResult?.score ?? 100,
      severity: _riskResult?.severity ?? 'CRITICAL',
    );

    // 3. Show Emergency Call Sheet with auto-call countdown
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => const EmergencyCallSheet(),
    );

    // 4. After call sheet is dismissed → navigate to Safety Assistant
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SafetyAssistantScreen(
          riskResult: _riskResult,
        ),
      ),
    );
  }

  Future<void> _saveIncident({required bool isFalseAlarm}) async {
    final double lat = _currentPosition?.latitude ?? AppConstants.defaultLat;
    final double lng = _currentPosition?.longitude ?? AppConstants.defaultLng;

    await DatabaseService().insertIncident({
      'timestamp': DateTime.now().toIso8601String(),
      'latitude': lat,
      'longitude': lng,
      'risk_score': _riskResult?.score ?? 0,
      'severity': _riskResult?.severity ?? 'UNKNOWN',
      'impact_force': widget.snapshot.impactForce,
      'rotation_force': widget.snapshot.rotationForce,
      'speed_change': widget.snapshot.speedDelta,
      'inactivity_duration': widget.snapshot.inactivitySeconds,
      'explanations': _riskResult != null
          ? jsonEncode(_riskResult!.explanations)
          : '[]',
      'ai_source': 'auto',
      'synced': 0,
      'false_alarm': isFalseAlarm ? 1 : 0,
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 80),
              const SizedBox(height: 24),
              const Text(
                "ACCIDENT DETECTED",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              const Text(
                "Sending SOS in",
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 32),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: _timeLeft / AppConstants.sosCountdownSeconds,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[800],
                      color: Colors.redAccent,
                    ),
                  ),
                  Text(
                    "$_timeLeft",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // GPS status indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _currentPosition != null ? Icons.location_on : Icons.location_searching,
                    color: _currentPosition != null ? Colors.greenAccent : Colors.white38,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _currentPosition != null
                        ? "GPS: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}"
                        : "Locating…",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              if (_isProcessing)
                const CircularProgressIndicator(color: Colors.white24)
              else if (_riskResult != null)
                AiExplanationCard(
                  riskScore: _riskResult!.score,
                  severity: _riskResult!.severity,
                  explanations: _riskResult!.explanations,
                ),

              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: _cancelSos,
                child: const Text(
                  "I'M OK – CANCEL SOS",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
