import 'package:flutter/material.dart';

class AiExplanationCard extends StatelessWidget {
  final int riskScore;
  final String severity;
  final List<String> explanations;

  const AiExplanationCard({
    super.key,
    required this.riskScore,
    required this.severity,
    required this.explanations,
  });

  Color _getSeverityColor() {
    switch (severity.toUpperCase()) {
      case 'MINOR': return Colors.green;
      case 'MODERATE': return Colors.orange;
      case 'SEVERE': return Colors.deepOrangeAccent;
      case 'CRITICAL': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    Color severityColor = _getSeverityColor();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: severityColor.withValues(alpha: 0.1),
        border: Border.all(color: severityColor.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Risk Score: $riskScore%",
                style: const TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: severityColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  severity.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Why was this flagged?",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          if (explanations.isEmpty)
            const Text("No detailed reasons available.", style: TextStyle(color: Colors.white54)),
          ...explanations.map((reason) => Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("✓ ", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Text(
                    reason,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
