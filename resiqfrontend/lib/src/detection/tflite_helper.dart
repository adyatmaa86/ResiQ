import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TfliteHelper {
  static Interpreter? _interpreter;
  static List<String>? _labels;
  static bool _isLoaded = false;

  static bool get isLoaded => _isLoaded;

  // Load model and labels from assets
  static Future<void> initModel() async {
    if (_isLoaded) return;
    try {
      // Load interpreter
      _interpreter = await Interpreter.fromAsset('assets/model/model.tflite');
      
      // Load labels
      final labelData = await rootBundle.loadString('assets/model/labels.txt');
      _labels = labelData
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      _isLoaded = true;
      debugPrint('TFLite Model and Labels loaded successfully.');
    } catch (e) {
      debugPrint('Error loading TFLite Model: $e');
    }
  }

  // Classify waste from image file path
  static Future<Map<String, dynamic>?> classifyImage(String imagePath) async {
    if (!_isLoaded || _interpreter == null || _labels == null) {
      await initModel();
    }
    if (_interpreter == null || _labels == null) return null;

    try {
      // Read bytes from file
      final fileBytes = await File(imagePath).readAsBytes();
      
      // Decode image using image package
      final image = img.decodeImage(fileBytes);
      if (image == null) return null;

      // Resize image to 224x224 as expected by MobileNetV2
      final resizedImage = img.copyResize(image, width: 224, height: 224);

      // Memory-efficient contiguous buffer (Float32List): [1 * 224 * 224 * 3]
      var input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedImage.getPixel(x, y);
          input[pixelIndex++] = (pixel.r.toDouble() / 127.5) - 1.0;
          input[pixelIndex++] = (pixel.g.toDouble() / 127.5) - 1.0;
          input[pixelIndex++] = (pixel.b.toDouble() / 127.5) - 1.0;
        }
      }

      // Prepare output buffer: shape [1, num_classes]
      var output = List.generate(1, (i) => List.filled(_labels!.length, 0.0));

      // Run inference with reshaped contiguous Float32List
      _interpreter!.run(input.reshape([1, 224, 224, 3]), output);

      // Parse result
      List<double> probabilities = output[0];
      double maxProb = -1.0;
      int maxIndex = -1;

      for (int i = 0; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
          maxProb = probabilities[i];
          maxIndex = i;
        }
      }

      if (maxIndex != -1) {
        String label = _labels![maxIndex];
        debugPrint('Detected: $label (${(maxProb * 100).toStringAsFixed(1)}%)');
        return {
          'label': label,
          'confidence': maxProb,
          'probabilities': probabilities,
        };
      }
    } catch (e) {
      debugPrint('Error during image classification: $e');
    }
    return null;
  }

  static void dispose() {
    _interpreter?.close();
    _isLoaded = false;
  }
}
