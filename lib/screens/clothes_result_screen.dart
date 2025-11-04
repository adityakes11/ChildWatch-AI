import 'dart:io';
import 'package:flutter/material.dart';

class ClothResultScreen extends StatelessWidget {
  final bool isMatch;
  final String similarity;
  final File childImage;
  final File cctvImage;

  const ClothResultScreen({
    super.key,
    required this.isMatch,
    required this.similarity,
    required this.childImage,
    required this.cctvImage,
  });

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isMatch ? Colors.green : Colors.red;
    final IconData icon = isMatch ? Icons.check_circle : Icons.cancel;
    final String verdict =
    isMatch ? "Clothes Matched" : "No Match Detected";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: accentColor,
        title: const Text(
          "Detection Result",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // Verdict Section
              AnimatedScale(
                scale: 1.05,
                duration: const Duration(milliseconds: 600),
                child: Column(
                  children: [
                    Icon(icon, color: accentColor, size: 80),
                    const SizedBox(height: 12),
                    Text(
                      verdict,
                      style: TextStyle(
                        fontSize: 26,
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Similarity: $similarity%",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Images Side-by-Side
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _imageCard(
                        title: "Missing Child",
                        image: childImage,
                        accent: accentColor,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _imageCard(
                        title: "CCTV Frame",
                        image: cctvImage,
                        accent: accentColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Run Another Test Button
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.restart_alt, color: Colors.white),
                label: const Text(
                  "Run Another Test",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 📸 Image card widget
  Widget _imageCard({
    required String title,
    required File image,
    required Color accent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: accent.withOpacity(0.7), width: 1.8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.9),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: Image.file(
                image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
