import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class ClothesMatcher {
  Interpreter? _interpreter;
  bool _isLoaded = false;
  late List<int> _inputShape;
  late List<int> _outputShape;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/clothes_matcher.tflite');
      _inputShape = _interpreter!.getInputTensor(0).shape;
      _outputShape = _interpreter!.getOutputTensor(0).shape;
      _isLoaded = true;

      print("✅ Clothes model loaded");
      print("📏 Input shape: $_inputShape");
      print("📏 Output shape: $_outputShape");
    } catch (e) {
      print("❌ Failed to load clothes model: $e");
      rethrow;
    }
  }

  /// Extract RGB safely for all versions of `image` package
  List<int> _pixelToRgb(dynamic pixel) {
    try {
      // In most versions of `image`, pixel is int (ARGB)
      final int value = pixel is int ? pixel : pixel.toInt();
      final r = (value >> 16) & 0xFF;
      final g = (value >> 8) & 0xFF;
      final b = value & 0xFF;
      return [r, g, b];
    } catch (_) {
      // Fallback to zeros if extraction fails
      return [0, 0, 0];
    }
  }

  Future<List<double>> getEmbedding(File imageFile) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception("Model not loaded. Call loadModel() first.");
    }

    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception("❌ Unable to decode image");

    final int h = _inputShape.length > 1 ? _inputShape[1] : 28;
    final int w = _inputShape.length > 2 ? _inputShape[2] : 28;
    final int c = _inputShape.length > 3 ? _inputShape[3] : 1;

    final resized = img.copyResize(decoded, width: w, height: h);

    final inputBuffer = Float32List(1 * h * w * c);
    int idx = 0;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final rgb = _pixelToRgb(resized.getPixelSafe(x, y));
        final r = rgb[0];
        final g = rgb[1];
        final b = rgb[2];

        if (c == 1) {
          final gray = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0;
          inputBuffer[idx++] = gray;
        } else {
          inputBuffer[idx++] = r / 255.0;
          inputBuffer[idx++] = g / 255.0;
          inputBuffer[idx++] = b / 255.0;
        }
      }
    }

    final inputTensor = inputBuffer.reshape([1, h, w, c]);
    final output = List.generate(1, (_) => List.filled(_outputShape.last, 0.0));

    _interpreter!.run(inputTensor, output);

    final List<double> embedding =
    output[0].map((e) => (e as num).toDouble()).toList();

    // Normalize embedding
    final norm = math.sqrt(embedding.fold(0.0, (sum, v) => sum + v * v));
    final normalized =
    embedding.map((e) => e / (norm + 1e-10)).toList();

    print("🔹 Embedding sample: ${normalized.take(6)}");
    return normalized;
  }

  double cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) return 0.0;
    double dot = 0, na = 0, nb = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      na += a[i] * a[i];
      nb += b[i] * b[i];
    }
    final sim = dot / (math.sqrt(na * nb) + 1e-10);
    return ((sim + 1) / 2).clamp(0.0, 1.0); // 0..1 range
  }

  void close() {
    _interpreter?.close();
    _isLoaded = false;
  }
}
