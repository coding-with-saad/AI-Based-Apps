import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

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
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  static const double uncertainThreshold = 0.60;
  static const String modelVersion = '1.0.0';

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Load labels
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
            'Model labels asset (assets/models/labels.txt) is missing. Please add labels.txt to mobile/assets/models/.');
      }

      // 2. Load TFLite Model
      try {
        _interpreter = await Interpreter.fromAsset(
            'assets/models/garbage_classifier.tflite');
      } catch (_) {
        throw Exception(
            'TFLite model file (assets/models/garbage_classifier.tflite) is missing! Please place the Colab-exported garbage_classifier.tflite model into mobile/assets/models/.');
      }

      // 3. Validate Tensor Shapes
      final inputShape = _interpreter!.getInputTensor(0).shape;
      final outputShape = _interpreter!.getOutputTensor(0).shape;

      if (inputShape.length != 4 ||
          inputShape[1] != 224 ||
          inputShape[2] != 224 ||
          inputShape[3] != 3) {
        throw Exception(
            'Invalid input tensor shape: expected [1, 224, 224, 3], got $inputShape.');
      }
      if (outputShape.length != 2 || outputShape[1] != _labels.length) {
        throw Exception(
            'Invalid output tensor shape: expected [1, ${_labels.length}], got $outputShape.');
      }

      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      rethrow;
    }
  }

  Future<PredictionResult> classifyImage(String imagePath) async {
    if (!_isInitialized || _interpreter == null) {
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

    // Build input tensor: [1, 224, 224, 3]
    var input = List.generate(
      1,
      (batch) => List.generate(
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

    // Output tensor: [1, 10]
    var output = List.generate(1, (batch) => List.filled(_labels.length, 0.0));

    // Execute genuine TFLite inference
    _interpreter!.run(input, output);

    final floatScores = output[0];
    double maxConfidence = -1.0;
    int maxIndex = 0;

    for (int i = 0; i < floatScores.length; i++) {
      if (floatScores[i] > maxConfidence) {
        maxConfidence = floatScores[i];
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
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}
