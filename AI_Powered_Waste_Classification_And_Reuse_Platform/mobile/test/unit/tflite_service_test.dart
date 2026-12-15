import 'package:flutter_test/flutter_test.dart';
import 'package:greenguardian_mobile/core/services/tflite_service.dart';

void main() {
  group('TfliteService Unit Tests', () {
    test(
      'Service prevents fake predictions when model assets are missing',
      () async {
        final service = TfliteService();
        expect(() => service.initialize(), throwsException);
      },
    );

    test('PredictionResult correctly models confidence and uncertainty', () {
      final candidates = [
        PredictionCandidate(label: 'Plastic', confidence: 0.55),
        PredictionCandidate(label: 'Mixed Trash', confidence: 0.35),
      ];

      final result = PredictionResult(
        label: 'Plastic',
        confidence: 0.55,
        modelVersion: '1.0.0',
        isUncertain: true,
        top2Candidates: candidates,
      );

      expect(result.label, equals('Plastic'));
      expect(result.confidence, equals(0.55));
      expect(result.isUncertain, isTrue);
      expect(result.top2Candidates.length, equals(2));
      expect(result.top2Candidates[0].label, equals('Plastic'));
      expect(result.top2Candidates[1].label, equals('Mixed Trash'));
    });
  });
}
