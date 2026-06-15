import 'package:flutter/material.dart';
import '../../services/sensor_service.dart';
import 'crash_verification_overlay.dart';

class AccidentDetectorWidget extends StatefulWidget {
  final Widget child;

  const AccidentDetectorWidget({super.key, required this.child});

  @override
  State<AccidentDetectorWidget> createState() => _AccidentDetectorWidgetState();
}

class _AccidentDetectorWidgetState extends State<AccidentDetectorWidget> {
  AccidentState _currentState = AccidentState.none;
  bool _isHandlingCrash = false;

  @override
  void initState() {
    super.initState();
    SensorService().accidentStateStream.listen((state) {
      if (!mounted || _isHandlingCrash) return;

      setState(() {
        _currentState = state;
      });

      if (state == AccidentState.detected) {
        _handleCrashDetected();
      }
    });
  }

  void _handleCrashDetected() async {
    _isHandlingCrash = true;
    final snapshot = SensorService().getSnapshot();
    
    // Stop sensor listening temporarily while in SOS flow
    SensorService().reset();

    // Show Smart Verification Overlay — the overlay itself handles
    // pushing SosCountdownScreen if the crash is confirmed.
    // Returns true if confirmed, false if dismissed as false alarm.
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CrashVerificationOverlay(snapshot: snapshot),
    );

    if (!mounted) return;
    _isHandlingCrash = false;
    _currentState = AccidentState.none;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_currentState == AccidentState.possible)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Possible unusual movement detected. Monitoring...",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
