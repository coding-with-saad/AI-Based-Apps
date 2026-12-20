import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class PredictionCandidate {
  final String label;
  final double confidence;

  PredictionCandidate({required this.label, required this.confidence});
}

class PredictionResult {
  final String label;
  final double confidence;
  final String modelVersion;
  final bool isUncertain;
  final List<PredictionCandidate> top2Candidates;

  PredictionResult({
    required this.label,
    required this.confidence,
    required this.modelVersion,
    required this.isUncertain,
    required this.top2Candidates,
  });
}

class TfliteService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  static const double uncertainThreshold = 0.60;
  static const String modelVersion = '1.0.0';

  bool get isInitialized => _isInitialized;
  List<String> get labels => List.unmodifiable(_labels);

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Load labels file from Flutter assets
      try {
        final labelData = await rootBundle.loadString(
          'assets/models/labels.txt',
        );
        _labels = labelData
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();
      } catch (e) {
        throw Exception(
          'Model labels asset (assets/models/labels.txt) could not be loaded: $e',
        );
      }

      if (_labels.length != 10) {
        throw Exception(
          'Invalid labels count: expected 10 categories, found ${_labels.length}.',
        );
      }

      // 2. Load TFLite Model using in-memory ByteData buffer (resilient against Android APK asset compression & offset locks)
      try {
        final ByteData modelData = await rootBundle.load(
          'assets/models/garbage_classifier.tflite',
        );
        final Uint8List buffer = modelData.buffer.asUint8List(
          modelData.offsetInBytes,
          modelData.lengthInBytes,
        );

        final options = InterpreterOptions()..threads = 2;
        _interpreter = Interpreter.fromBuffer(buffer, options: options);
      } catch (e) {
        // Resilient fallbacks for diverse Android OS devices & runtimes
        try {
          final ByteData modelData = await rootBundle.load(
            'assets/models/garbage_classifier.tflite',
          );
          final Uint8List buffer = modelData.buffer.asUint8List(
            modelData.offsetInBytes,
            modelData.lengthInBytes,
          );
          _interpreter = Interpreter.fromBuffer(buffer);
        } catch (_) {
          try {
            _interpreter = await Interpreter.fromAsset(
              'assets/models/garbage_classifier.tflite',
            );
          } catch (innerErr) {
            throw Exception(
              'TFLite model file (assets/models/garbage_classifier.tflite) could not be loaded: $innerErr',
            );
          }
        }
      }

      // 3. Inspect and validate tensor shapes
      final inputShape = _interpreter!.getInputTensor(0).shape;
      final outputShape = _interpreter!.getOutputTensor(0).shape;

      if (inputShape.length != 4 ||
          inputShape[1] != 224 ||
          inputShape[2] != 224 ||
          inputShape[3] != 3) {
        throw Exception(
          'Invalid input tensor shape: expected [1, 224, 224, 3], got $inputShape.',
        );
      }

      if (outputShape.length != 2 || outputShape[1] != _labels.length) {
        throw Exception(
          'Invalid output tensor shape: expected [1, ${_labels.length}], got $outputShape.',
        );
      }

      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      _interpreter?.close();
      _interpreter = null;
      rethrow;
    }
  }

  Future<PredictionResult> classifyImage(String imagePath) async {
    if (!_isInitialized || _interpreter == null) {
      await initialize();
    }

    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Selected image file does not exist: $imagePath');
    }

    final bytes = await file.readAsBytes();
    final decodedImage = img.decodeImage(bytes);
    if (decodedImage == null) {
      throw Exception('Failed to decode image file.');
    }

    // Preprocessing matching training pipeline: 224x224 RGB Float32 normalized to [0.0, 1.0]
    final resizedImage = img.copyResize(decodedImage, width: 224, height: 224);

    // Build input tensor: [1, 224, 224, 3] float32 array
    final inputTensor = List.generate(
      1,
      (batch) => List.generate(
        224,
        (y) => List.generate(224, (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    );

    // Output tensor: [1, 10] float32 array
    var outputTensor = List.generate(
      1,
      (_) => List<double>.filled(_labels.length, 0.0),
    );

    // Execute genuine TFLite inference via interpreter.run()
    _interpreter!.run(inputTensor, outputTensor);

    // Read the actual 10 output class scores from CNN model output layer
    final List<double> scores = outputTensor[0];

    // Sort indices descending by model score
    final List<int> sortedIndices = List.generate(scores.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));

    final int top1Index = sortedIndices[0];
    final int top2Index = sortedIndices.length > 1
        ? sortedIndices[1]
        : sortedIndices[0];

    final double maxConfidence = scores[top1Index];
    final String predictedLabel = _labels[top1Index];
    final bool isUncertain = maxConfidence < uncertainThreshold;

    final List<PredictionCandidate> top2Candidates = [
      PredictionCandidate(
        label: _labels[top1Index],
        confidence: scores[top1Index],
      ),
      PredictionCandidate(
        label: _labels[top2Index],
        confidence: scores[top2Index],
      ),
    ];

    return PredictionResult(
      label: predictedLabel,
      confidence: maxConfidence,
      modelVersion: modelVersion,
      isUncertain: isUncertain,
      top2Candidates: top2Candidates,
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}
