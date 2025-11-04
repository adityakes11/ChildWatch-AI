import 'package:face_match_app/widgets/bottom_navbar.dart';
import 'package:flutter/material.dart';
import '../helper/report_manager.dart';
import 'home_screen.dart';

class MatchResultScreen extends StatelessWidget {
  final double similarity; // 0–1 score
  final double timestamp;
  final String childName;

  const MatchResultScreen({
    super.key,
    required this.similarity,
    required this.timestamp,
    this.childName = "Unknown Child",
  });

  @override
  Widget build(BuildContext context) {
    final percent = similarity * 100;
    final isMatch = percent >= 50.0;

    // Save result to history
    ReportManager.addReport(
      name: childName,
      probability: percent,
      timestamp: isMatch ? timestamp : null,
      isMatch: isMatch,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFEAEA),
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text(
          "Match Result",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isMatch ? Icons.verified_user : Icons.error_outline,
                  color: isMatch ? Colors.green : Colors.redAccent,
                  size: 90,
                ),
                const SizedBox(height: 20),
                Text(
                  isMatch ? "✅ Match Found!" : "❌ No Match Found",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isMatch ? Colors.green : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 16),

                // Reunion Probability
                Text(
                  "Reunion Probability Score: ${percent.toStringAsFixed(2)}%",
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),

                // Timestamp only if match
                if (isMatch) ...[
                  const SizedBox(height: 10),
                  Text(
                    "Timestamp: ${timestamp.toStringAsFixed(2)} sec",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black54,
                    ),
                  ),
                ],

                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const MainBottomNav()),
                          (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home),
                  label: const Text("Back to Home"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
