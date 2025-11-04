import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

/// SocialMediaMatcher
/// Loads FaceNet / ArcFace .tflite model and compares an input face with stored embeddings.
class SocialMediaMatcher {
  Interpreter? _interpreter;
  List<List<double>>? _embeddings;
  List<dynamic>? _metadata;

  /// 🔹 Initialize FaceNet model and embeddings.json
  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/facenet_keras_quant.tflite');
      print("✅ FaceNet model loaded.");

      final jsonData = await rootBundle.loadString('assets/data/embeddings.json');
      final data = json.decode(jsonData);

      _embeddings = (data['embeddings'] as List)
          .map((e) => (e as List).map((v) => (v as num).toDouble()).toList())
          .toList();
      _metadata = data['metadata'];

      print("✅ Loaded ${_embeddings!.length} embeddings successfully.");
    } catch (e) {
      print("❌ Initialization error: $e");
      rethrow;
    }
  }

  /// 🔹 Convert pixel safely to RGB list
  List<int> _pixelToRgb(dynamic pixel) {
    if (pixel is int) {
      // image v3.x
      return [(pixel >> 16) & 0xFF, (pixel >> 8) & 0xFF, pixel & 0xFF];
    }
    try {
      // image v4.x
      return [pixel.r as int, pixel.g as int, pixel.b as int];
    } catch (_) {
      return [0, 0, 0];
    }
  }

  /// 🔹 Manual resize + crop to 160×160 square
  img.Image _resizeToSquare(img.Image src, int size) {
    int shortest = math.min(src.width, src.height);
    int xOffset = (src.width - shortest) ~/ 2;
    int yOffset = (src.height - shortest) ~/ 2;

    final cropped = img.copyCrop(src, x: xOffset, y: yOffset, width: shortest, height: shortest);
    final resized = img.copyResize(cropped, width: size, height: size);
    return resized;
  }

  /// 🔹 Preprocess image & extract embedding dynamically (works for 128D or 512D)
  Future<List<double>> _preprocessImage(File imageFile) async {
    if (_interpreter == null) {
      throw Exception("❌ Model not initialized. Call initialize() first.");
    }

    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception("❌ Failed to decode image.");

    final resized = _resizeToSquare(decoded, 160);

    // Convert to Float32 input tensor
    final Float32List input = Float32List(1 * 160 * 160 * 3);
    int index = 0;

    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final rgb = _pixelToRgb(resized.getPixel(x, y));
        input[index++] = (rgb[0] - 128) / 128.0;
        input[index++] = (rgb[1] - 128) / 128.0;
        input[index++] = (rgb[2] - 128) / 128.0;
      }
    }

    final inputBuffer = input.reshape([1, 160, 160, 3]);

    // ✅ Auto-detect output shape (e.g. [1, 128] or [1, 512])
    final outputTensors = _interpreter!.getOutputTensors();
    final outputShape = outputTensors.first.shape;
    final outputSize = outputShape.last;

    final outputBuffer = List.generate(1, (_) => List.filled(outputSize, 0.0));
    _interpreter!.run(inputBuffer, outputBuffer);

    return List<double>.from(outputBuffer[0]);
  }

  /// 🔹 Compute cosine similarity
  double _cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0.0;
    double normA = 0.0;
    double normB = 0.0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0.0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }

  /// 🔹 Compare input image with stored embeddings
  Future<Map<String, dynamic>> findMatch(File imageFile, {double threshold = 0.75}) async {
    if (_embeddings == null || _metadata == null) {
      throw Exception("❌ Embeddings not loaded. Call initialize() first.");
    }

    final inputEmbedding = await _preprocessImage(imageFile);

    double bestScore = -1;
    int bestIndex = -1;

    for (int i = 0; i < _embeddings!.length; i++) {
      final emb = _embeddings![i];

      // Adjust length if mismatch (e.g. embeddings 512 vs model 128)
      final minLen = math.min(emb.length, inputEmbedding.length);
      final score = _cosineSimilarity(
        inputEmbedding.sublist(0, minLen),
        emb.sublist(0, minLen),
      );

      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }

    if (bestScore >= threshold) {
      return {
        "match": true,
        "score": bestScore,
        "metadata": _metadata![bestIndex],
      };
    } else {
      return {
        "match": false,
        "score": bestScore,
      };
    }
  }

  /// 🔹 Cleanup
  void close() {
    _interpreter?.close();
    _interpreter = null;
    print("🧹 Interpreter closed.");
  }
}
