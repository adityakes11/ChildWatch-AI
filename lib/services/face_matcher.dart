import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// FaceMatcher
/// Loads FaceNet TFLite model and computes face embeddings.
/// Can compare a reference image with CCTV video frames.
class FaceMatcher {
  Interpreter? _interpreter;
  bool _isLoaded = false;

  /// 🔹 Load FaceNet model from assets
  Future<void> loadModel() async {
    try {
      _interpreter =
      await Interpreter.fromAsset('assets/models/facenet_keras_quant.tflite');
      _isLoaded = true;
      print("✅ FaceNet model loaded successfully!");
    } catch (e) {
      print("❌ Failed to load model: $e");
      rethrow;
    }
  }

  /// 🔹 Convert pixel to RGB list (works with image v3 & v4)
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

  /// 🔹 Convert an image file into a FaceNet embedding
  Future<List<double>> getEmbedding(File imageFile) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception("Model not loaded. Call loadModel() first.");
    }

    final rawBytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) throw Exception("❌ Unable to decode image.");

    // Resize to FaceNet expected input size (160x160)
    final resized = img.copyResize(decoded, width: 160, height: 160);

    // Convert to RGB image to avoid alpha channel errors
    final rgbImage = img.Image(
      width: resized.width,
      height: resized.height,
      numChannels: 3,
    );

    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final p = resized.getPixel(x, y);
        final rgb = _pixelToRgb(p);
        rgbImage.setPixelRgb(x, y, rgb[0], rgb[1], rgb[2]);
      }
    }

    // Prepare input tensor [1, 160, 160, 3]
    final Float32List input = Float32List(1 * 160 * 160 * 3);
    int index = 0;
    for (int y = 0; y < rgbImage.height; y++) {
      for (int x = 0; x < rgbImage.width; x++) {
        final p = rgbImage.getPixel(x, y);
        final rgb = _pixelToRgb(p);
        input[index++] = rgb[0] / 255.0;
        input[index++] = rgb[1] / 255.0;
        input[index++] = rgb[2] / 255.0;
      }
    }

    final inputBuffer = input.reshape([1, 160, 160, 3]);
    final outputBuffer = List.filled(128, 0.0).reshape([1, 128]);

    _interpreter!.run(inputBuffer, outputBuffer);

    return List<double>.from(outputBuffer[0]);
  }

  /// 🔹 Cosine similarity between embeddings (range 0–1)
  double cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0, normA = 0, normB = 0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0.0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }

  /// 🔹 Main: Scan CCTV video for best match with reference image
  ///
  /// Returns:
  /// {
  ///   "similarity": 0.82,
  ///   "timestamp": 6.0
  /// }
  Future<Map<String, double>> scanVideo(File refImage, File videoFile) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception("Model not loaded. Call loadModel() first.");
    }

    final refEmb = await getEmbedding(refImage);
    final tmpDir = await getTemporaryDirectory();

    double bestScore = -1;
    double bestTimestamp = 0.0;

    // ⏱ Sample frames every 2 seconds (0–10 s)
    final frameTimes = [0, 2, 4, 6, 8, 10];

    for (final t in frameTimes) {
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: videoFile.path,
        timeMs: t * 1000,
        thumbnailPath: tmpDir.path,
        imageFormat: ImageFormat.JPEG,
        quality: 75,
      );

      if (thumbPath == null) continue;
      final frameFile = File(thumbPath);

      try {
        final frameEmb = await getEmbedding(frameFile);
        final sim = cosineSimilarity(refEmb, frameEmb);
        print("🕒 Frame $t s → Similarity = ${(sim * 100).toStringAsFixed(2)}%");

        if (sim > bestScore) {
          bestScore = sim;
          bestTimestamp = t.toDouble();
        }

        // 🚀 Early stop if strong match found
        if (sim > 0.8) break;
      } catch (e) {
        print("⚠️ Frame $t skipped: $e");
      }
    }

    return {
      "similarity": bestScore,
      "timestamp": bestTimestamp,
    };
  }

  /// 🔹 Release resources
  void close() {
    _interpreter?.close();
    _isLoaded = false;
    print("🧹 FaceMatcher resources released.");
  }
}
