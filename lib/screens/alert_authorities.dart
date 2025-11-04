import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math';

class AlertAuthoritiesScreen extends StatefulWidget {
  const AlertAuthoritiesScreen({super.key});

  @override
  State<AlertAuthoritiesScreen> createState() => _AlertAuthoritiesScreenState();
}

class _AlertAuthoritiesScreenState extends State<AlertAuthoritiesScreen> {
  bool _sending = false;
  bool _alertTriggered = false;
  double _reunionProbability = 0.0;
  Map<String, dynamic>? _mockReport;

  @override
  void initState() {
    super.initState();
    _generateMockReport();
  }

  /// 🧠 Generate a random dummy detection result (mock data)
  void _generateMockReport() {
    // Mock random probability between 70–99
    final random = Random();
    _reunionProbability = 70 + random.nextInt(30) + random.nextDouble();

    _mockReport = {
      "childName": "Unidentified Minor (approx. 8 yrs)",
      "location": "Sector 12, New Delhi",
      "timestamp": DateTime.now().toString().substring(0, 19),
      "imageDetected": "assets/images/mock_child.jpg",
      "probability": _reunionProbability,
      "contacts": [
        {"name": "Delhi Police HQ", "phone": "100"},
        {"name": "SaveTheChild NGO", "phone": "+91 98765 43210"},
        {"name": "Women & Child Helpline", "phone": "1098"},
      ]
    };

    if (_reunionProbability > 80) {
      // Automatically trigger alert suggestion
      Future.delayed(const Duration(seconds: 1), () {
        setState(() => _alertTriggered = true);
      });
    }
  }

  /// 🚨 Send mock alert
  Future<void> _sendAlert() async {
    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 3));
    setState(() => _sending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("🚨 Alert sent to nearby authorities successfully!"),
        backgroundColor: Colors.redAccent,
      ),
    );

    Navigator.pop(context);
  }

  /// 🧾 Build contact card
  Widget _buildContactCard(Map contact) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: ListTile(
        leading: const Icon(Icons.account_balance, color: Colors.redAccent),
        title: Text(contact["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(contact["phone"]),
        trailing: IconButton(
          icon: const Icon(Icons.phone, color: Colors.redAccent),
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highConfidence = _reunionProbability > 80;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Alert Authorities"),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // 🔍 Header Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: highConfidence ? Colors.redAccent.withOpacity(0.1) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: highConfidence ? Colors.redAccent : Colors.grey,
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "Reunion Probability Score",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${_reunionProbability.toStringAsFixed(2)}%",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: highConfidence ? Colors.redAccent : Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    highConfidence
                        ? "⚠️ High probability detected — recommended to alert authorities."
                        : "Low probability — no alert required.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            if (_mockReport != null)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // 🧒 Child Info
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("🧒 Child Info",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.redAccent)),
                              const SizedBox(height: 8),
                              Text("Name: ${_mockReport!["childName"]}",
                                  style: const TextStyle(fontSize: 16)),
                              Text("Detected Location: ${_mockReport!["location"]}",
                                  style: const TextStyle(fontSize: 16)),
                              Text("Time: ${_mockReport!["timestamp"]}",
                                  style: const TextStyle(fontSize: 16)),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // 🏢 Nearby Contacts
                      const Text(
                        "Nearby Authorities & NGOs",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.redAccent),
                      ),
                      const SizedBox(height: 8),
                      ..._mockReport!["contacts"].map<Widget>(_buildContactCard).toList(),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // 🚨 Send Alert Button
            if (_alertTriggered && !_sending)
              ElevatedButton.icon(
                onPressed: _sendAlert,
                icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
                label: const Text(
                  "Send Emergency Alert",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                ),
              ),

            if (_sending)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(color: Colors.redAccent, strokeWidth: 3),
              ),
          ],
        ),
      ),
    );
  }
}
