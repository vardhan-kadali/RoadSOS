import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/sensor_service.dart';
import '../../services/ai_risk_service.dart';
import '../../services/risk_engine.dart';
import '../../services/sms_service.dart';
import '../../services/database_service.dart';
import '../../core/utils/constants.dart';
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

  @override
  void initState() {
    super.initState();
    _fetchRiskScore();
  }

  Future<void> _fetchRiskScore() async {
    // Start countdown immediately so user isn't waiting
    _startTimer();
    
    // Fetch AI risk score concurrently
    RiskResult result = await AiRiskService().evaluateRisk(widget.snapshot);
    if (mounted) {
      setState(() {
        _riskResult = result;
        _isProcessing = false;
      });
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
    
    // Save as false alarm
    _saveIncident(isFalseAlarm: true);
    
    Navigator.of(context).pop(); // Dismiss back to dashboard
  }

  Future<void> _executeSosFlow() async {
    _timer?.cancel();
    
    // 1. Save incident to SQLite
    await _saveIncident(isFalseAlarm: false);
    
    // 2. Open native SMS app (this puts RoadSOS in background temporarily)
    // We provide some dummy GPS coordinates here, in a real app use geolocator
    await SmsService().sendEmergencySms(
      lat: AppConstants.defaultLat, 
      lng: AppConstants.defaultLng, 
      riskScore: _riskResult?.score ?? 100, 
      severity: _riskResult?.severity ?? 'CRITICAL',
    );

    // 3. Show Emergency Call Sheet with auto-call timer
    // We use Future.delayed to ensure the sheet opens even if SMS intent takes time
    if (mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: Colors.transparent,
        builder: (_) => const EmergencyCallSheet(),
      );
    }
  }

  Future<void> _saveIncident({required bool isFalseAlarm}) async {
    await DatabaseService().insertIncident({
      'timestamp': DateTime.now().toIso8601String(),
      'latitude': AppConstants.defaultLat,
      'longitude': AppConstants.defaultLng,
      'risk_score': _riskResult?.score ?? 0,
      'severity': _riskResult?.severity ?? 'UNKNOWN',
      'impact_force': widget.snapshot.impactForce,
      'rotation_force': widget.snapshot.rotationForce,
      'speed_change': widget.snapshot.speedDelta,
      'inactivity_duration': widget.snapshot.inactivitySeconds,
      'explanations': _riskResult != null ? '["${_riskResult!.explanations.join('","')}"]' : '[]',
      'ai_source': 'auto', // simplify for now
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
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2),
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
                    style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: _cancelSos,
                child: const Text("I'M OK - CANCEL SOS", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
