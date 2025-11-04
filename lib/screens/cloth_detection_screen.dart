import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/clothes_matcher.dart';
import 'clothes_result_screen.dart';

class ClothDetectionScreen extends StatefulWidget {
  const ClothDetectionScreen({super.key});

  @override
  State<ClothDetectionScreen> createState() => _ClothDetectionScreenState();
}

class _ClothDetectionScreenState extends State<ClothDetectionScreen> {
  File? _childImage;
  File? _cctvImage;
  bool _isScanning = false;
  String _status = "";
  final ClothesMatcher _matcher = ClothesMatcher();
  bool _modelLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    setState(() => _status = "⏳ Loading clothes matcher model...");
    try {
      await _matcher.loadModel();
      setState(() {
        _modelLoaded = true;
        _status = "✅ Model loaded successfully!";
      });
    } catch (e) {
      setState(() => _status = "❌ Failed to load model: $e");
      debugPrint("❌ Clothes model loading error: $e");
    }
  }

  Future<void> _pickImage(bool isChild) async {
    final pickedFile =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        if (isChild) {
          _childImage = File(pickedFile.path);
        } else {
          _cctvImage = File(pickedFile.path);
        }
      });
    }
  }

  Future<void> _startScan() async {
    if (!_modelLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please wait — model is still loading."),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    if (_childImage == null || _cctvImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please upload both images first."),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }

    setState(() {
      _isScanning = true;
      _status = "🔍 Analyzing clothing similarity...";
    });

    try {
      // ✅ Extract embeddings
      final emb1 = await _matcher.getEmbedding(_childImage!);
      final emb2 = await _matcher.getEmbedding(_cctvImage!);

      // ✅ Calculate similarity and threshold (70%)
      final similarity = _matcher.cosineSimilarity(emb1, emb2);
      final similarityPercent = (similarity * 100).toStringAsFixed(2);
      final isMatch = similarity >= 0.7;

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClothResultScreen(
            isMatch: isMatch,
            similarity: similarityPercent,
            childImage: _childImage!,
            cctvImage: _cctvImage!,
          ),
        ),
      );
    } catch (e) {
      setState(() => _status = "⚠️ Error during detection: $e");
      debugPrint("⚠️ Clothes detection error: $e");
    } finally {
      setState(() => _isScanning = false);
    }
  }

  Widget _buildImageCard({
    required String title,
    required File? file,
    required VoidCallback onUpload,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "(Expected 28×28 grayscale image)",
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 10),
          file == null
              ? Column(
            children: const [
              Icon(Icons.image, size: 80, color: Colors.grey),
              SizedBox(height: 8),
              Text("No image selected",
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          )
              : ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              file,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: onUpload,
            icon: const Icon(Icons.upload),
            label: const Text("Upload Image"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _matcher.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEAEA),
      appBar: AppBar(
        title: const Text("Clothes Detection AI"),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildImageCard(
              title: "Missing Child Image",
              file: _childImage,
              onUpload: () => _pickImage(true),
            ),
            _buildImageCard(
              title: "CCTV Frame Image",
              file: _cctvImage,
              onUpload: () => _pickImage(false),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _startScan,
              icon: _isScanning
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : const Icon(Icons.search),
              label: Text(
                _isScanning ? "Scanning..." : "Start Detection",
                style: const TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
