import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/call_service.dart';
import '../safety_assistant/safety_assistant_screen.dart';

class EmergencyCallSheet extends StatefulWidget {
  const EmergencyCallSheet({super.key});

  @override
  State<EmergencyCallSheet> createState() => _EmergencyCallSheetState();
}

class _EmergencyCallSheetState extends State<EmergencyCallSheet> {
  int _timeLeft = 15;
  Timer? _tickTimer;
  bool _autoCallCancelled = false;

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  void _startTimers() {
    // Start the actual auto-call in CallService
    CallService().autoCallAfterDelay(const Duration(seconds: 15), onCallFired: () {
      if (mounted) {
        _navigateToAssistant();
      }
    });

    // Start UI tick timer
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  void _cancelAutoCall() {
    setState(() {
      _autoCallCancelled = true;
    });
    CallService().cancelAutoCall();
    _tickTimer?.cancel();
  }

  void _navigateToAssistant() {
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SafetyAssistantScreen()),
    );
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    CallService().cancelAutoCall(); // Ensure it's cancelled if sheet is dismissed manually
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Emergency Quick Call",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (!_autoCallCancelled && _timeLeft > 0) ...[
            Text(
              "Auto-calling 112 in $_timeLeft seconds...",
              style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _timeLeft / 15.0,
              backgroundColor: Colors.grey[800],
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
                minimumSize: const Size(double.infinity, 45),
              ),
              onPressed: _cancelAutoCall,
              child: const Text("Cancel Auto-Call", style: TextStyle(color: Colors.white)),
            ),
          ] else ...[
            const Text(
              "Auto-call cancelled. Tap a number to dial.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
          const SizedBox(height: 24),
          ListTile(
            tileColor: Colors.red.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.local_phone, color: Colors.red),
            title: const Text("112 - National Emergency", style: TextStyle(color: Colors.white)),
            onTap: () {
              _cancelAutoCall();
              CallService().call112();
              _navigateToAssistant();
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: Colors.orange.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.medical_services, color: Colors.orange),
            title: const Text("108 - Ambulance", style: TextStyle(color: Colors.white)),
            onTap: () {
              _cancelAutoCall();
              CallService().call108();
              _navigateToAssistant();
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: Colors.blue.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.person, color: Colors.blue),
            title: const Text("Trusted Contact", style: TextStyle(color: Colors.white)),
            onTap: () {
              _cancelAutoCall();
              CallService().callTrustedContact();
              _navigateToAssistant();
            },
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              _cancelAutoCall();
              _navigateToAssistant();
            },
            child: const Text("Skip to Voice Assistant", style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}
