import 'dart:io';
import 'package:flutter/material.dart';
import '../services/face_matcher.dart';
import 'match_result_screen.dart';

class FaceMatchProcessingScreen extends StatefulWidget {
  final File imageFile;
  final File videoFile;

  const FaceMatchProcessingScreen({
    super.key,
    required this.imageFile,
    required this.videoFile,
  });

  @override
  State<FaceMatchProcessingScreen> createState() =>
      _FaceMatchProcessingScreenState();
}

class _FaceMatchProcessingScreenState extends State<FaceMatchProcessingScreen> {
  final FaceMatcher _matcher = FaceMatcher();
  bool _loading = true;
  String _resultText = "Initializing model...";
  double? _similarity;
  double? _timestamp;

  @override
  void initState() {
    super.initState();
    _startProcessing();
  }

  Future<void> _startProcessing() async {
    try {
      setState(() => _resultText = "⏳ Loading model...");
      await _matcher.loadModel();

      setState(() => _resultText = "🔍 Scanning CCTV footage...");

      final result =
      await _matcher.scanVideo(widget.imageFile, widget.videoFile);

      setState(() {
        _similarity = result["similarity"];
        _timestamp = result["timestamp"];
        _resultText = "✅ Match analysis complete!";
        _loading = false;
      });

      if (mounted && _similarity != null) {
        await Future.delayed(const Duration(seconds: 1));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MatchResultScreen(
              similarity: _similarity!,
              timestamp: _timestamp ?? 0.0,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _resultText = "⚠️ Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEAEA),
      appBar: AppBar(
        title: const Text("Face Match Processing"),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.redAccent),
              const SizedBox(height: 20),
              Text(
                _resultText,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          )
              : const SizedBox(),
        ),
      ),
    );
  }
}
