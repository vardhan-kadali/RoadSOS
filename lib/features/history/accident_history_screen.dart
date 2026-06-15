import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../accident_detection/ai_explanation_card.dart';
import 'dart:convert';

class AccidentHistoryScreen extends StatefulWidget {
  const AccidentHistoryScreen({super.key});

  @override
  State<AccidentHistoryScreen> createState() => _AccidentHistoryScreenState();
}

class _AccidentHistoryScreenState extends State<AccidentHistoryScreen> {
  List<Map<String, dynamic>> _incidents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await DatabaseService().getAllIncidents();
    if (mounted) {
      setState(() {
        _incidents = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _openMap(double lat, double lng) async {
    final url = Uri.parse("https://maps.google.com/?q=$lat,$lng");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Accident History"),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _incidents.isEmpty
          ? const Center(
              child: Text("No incidents recorded.", style: TextStyle(color: Colors.white70, fontSize: 16)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _incidents.length,
              itemBuilder: (context, index) {
                final item = _incidents[index];
                
                List<String> explanations = [];
                if (item['explanations'] != null && item['explanations'].toString().isNotEmpty) {
                  try {
                    explanations = List<String>.from(jsonDecode(item['explanations']));
                  } catch (e) {
                    // Ignore parsing error
                  }
                }
                
                bool isSynced = item['synced'] == 1;
                bool isFalseAlarm = item['false_alarm'] == 1;
                DateTime timestamp = DateTime.parse(item['timestamp']);
                String formattedDate = "${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}";

                return Card(
                  color: AppColors.card,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ExpansionTile(
                    iconColor: Colors.white,
                    collapsedIconColor: Colors.white70,
                    title: Row(
                      children: [
                        if (isFalseAlarm)
                          const Icon(Icons.info_outline, color: Colors.yellow, size: 20)
                        else
                          Icon(Icons.warning, color: _getColorForSeverity(item['severity']), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          isFalseAlarm ? "False Alarm" : "Accident Detected",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    subtitle: Text(formattedDate, style: const TextStyle(color: Colors.white54)),
                    trailing: Icon(isSynced ? Icons.cloud_done : Icons.cloud_off, 
                      color: isSynced ? Colors.green : Colors.grey, size: 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.map, color: Colors.blueAccent),
                              label: const Text("View Location", style: TextStyle(color: Colors.blueAccent)),
                              onPressed: () => _openMap(item['latitude'], item['longitude']),
                            ),
                            const SizedBox(height: 12),
                            if (!isFalseAlarm)
                              AiExplanationCard(
                                riskScore: item['risk_score'],
                                severity: item['severity'],
                                explanations: explanations,
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }

  Color _getColorForSeverity(String severity) {
    switch (severity.toUpperCase()) {
      case 'MINOR': return Colors.green;
      case 'MODERATE': return Colors.orange;
      case 'SEVERE': return Colors.deepOrangeAccent;
      case 'CRITICAL': return Colors.red;
      default: return Colors.grey;
    }
  }
}
