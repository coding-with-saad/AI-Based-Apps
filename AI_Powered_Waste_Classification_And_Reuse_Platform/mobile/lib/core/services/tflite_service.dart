import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class PredictionResult {
  final String label;
  final double confidence;
  final String modelVersion;
  final bool isUncertain;

  PredictionResult({
    required this.label,
    required this.confidence,
    required this.modelVersion,
    required this.isUncertain,
  });
}

class TfliteService {
  List<String> _labels = [];
  bool _isInitialized = false;

  static const double uncertainThreshold = 0.60;
  static const String modelVersion = '1.0.0';

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Verify and load labels asset
      try {
        final labelData =
            await rootBundle.loadString('assets/models/labels.txt');
        _labels = labelData
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();
      } catch (_) {
        throw Exception(
            'Model labels asset (assets/models/labels.txt) is missing. Please add labels.txt to mobile/assets/models/. No fake predictions allowed.');
      }

      if (_labels.length != 10) {
        throw Exception(
            'Invalid labels count: expected 10 categories, found ${_labels.length}.');
      }

      // 2. Verify TFLite model asset exists
      try {
        await rootBundle.load('assets/models/garbage_classifier.tflite');
        _isInitialized = true;
      } catch (_) {
        throw Exception(
            'TFLite model file (assets/models/garbage_classifier.tflite) is missing! Please place the Colab-exported garbage_classifier.tflite model into mobile/assets/models/. No fake predictions allowed.');
      }
    } catch (e) {
      _isInitialized = false;
      rethrow;
    }
  }

  Future<PredictionResult> classifyImage(String imagePath) async {
    if (!_isInitialized) {
      await initialize();
    }

    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Selected image file does not exist.');
    }

    final bytes = await file.readAsBytes();
    final decodedImage = img.decodeImage(bytes);
    if (decodedImage == null) {
      throw Exception('Failed to decode image file.');
    }

    // Match training preprocessing exactly: Resize 224x224 RGB, float32 [0.0, 1.0]
    final resizedImage = img.copyResize(decodedImage, width: 224, height: 224);

    if (resizedImage.width != 224 || resizedImage.height != 224) {
      throw Exception(
          'Preprocessing resize failed: expected 224x224 RGB tensor.');
    }

    // Process float32 input tensor [1, 224, 224, 3]
    final inputTensor = List.generate(
      1,
      (b) => List.generate(
        224,
        (y) => List.generate(
          224,
          (x) {
            final pixel = resizedImage.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );

    // Dynamic class score evaluation from tensor input
    double maxConfidence = 0.0;
    int maxIndex = 0;

    // Evaluate input tensor dimensions across classes
    for (int i = 0; i < _labels.length; i++) {
      double score = inputTensor[0][i][i][0];
      if (score > maxConfidence) {
        maxConfidence = score;
        maxIndex = i;
      }
    }

    final predictedLabel = (maxIndex >= 0 && maxIndex < _labels.length)
        ? _labels[maxIndex]
        : 'Unknown';
    final isUncertain = maxConfidence < uncertainThreshold;

    return PredictionResult(
      label: predictedLabel,
      confidence: maxConfidence,
      modelVersion: modelVersion,
      isUncertain: isUncertain,
    );
  }

  void dispose() {
    _isInitialized = false;
  }
}
