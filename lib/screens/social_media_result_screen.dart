import 'package:flutter/material.dart';

class ScanResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;

  const ScanResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isMatch = result['match'] ?? false;
    final score = (result['score'] as double).toStringAsFixed(3);
    final metadata = result['metadata'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text('Scan Result'),
      ),
      body: Center(
        child: isMatch
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle,
                color: Colors.green, size: 100),
            const SizedBox(height: 20),
            Text("✅ Match Found! (Score: $score)",
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            if (metadata != null)
              Column(
                children: [
                  Text("File: ${metadata['file']}"),
                  Text("Subreddit: ${metadata['subreddit']}"),
                  Text("Title: ${metadata['title']}"),
                  const SizedBox(height: 10),
                  Text("URL: ${metadata['url']}"),
                ],
              )
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cancel, color: Colors.red, size: 100),
            const SizedBox(height: 20),
            Text("❌ No Match Found (Score: $score)",
                style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
