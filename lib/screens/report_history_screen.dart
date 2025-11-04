import 'package:flutter/material.dart';
import '../helper/report_manager.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = ReportManager.reports.reversed.toList(); // latest first

    return Scaffold(
      backgroundColor: const Color(0xFFFFEAEA),
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text("Report History"),
        centerTitle: true,
      ),
      body: reports.isEmpty
          ? const Center(
        child: Text(
          "No reports yet!",
          style: TextStyle(
            fontSize: 18,
            color: Colors.black54,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];
          return Card(
            elevation: 5,
            margin:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(report['image']),
                backgroundColor: Colors.white,
              ),
              title: Text(
                report['name'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Date: ${report['date']}"),
                  Text(
                    "Status: ${report['status']}",
                    style: TextStyle(
                      color: report['status'] == 'Match Found'
                          ? Colors.green
                          : Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text("Reunion Probability: ${report['probability']}"),
                  if (report['timestamp'] != null)
                    Text("Timestamp: ${report['timestamp']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
