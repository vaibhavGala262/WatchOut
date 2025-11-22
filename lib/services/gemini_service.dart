import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../utils/constants.dart';

class GeminiService {
  final List<String> _models = ['gemini-2.5-flash'];

  void init() {
    // No single model initialization needed as we iterate in analyzeImage
  }

  Future<String?> analyzeImage(Uint8List imageBytes) async {
    for (final modelName in _models) {
      try {
        print('Trying Gemini model: $modelName');
        final model = GenerativeModel(
          model: modelName,
          apiKey: AppConstants.geminiApiKey,
        );

        final content = [
          Content.multi([
            TextPart(
              'You are a navigation assistant for a blind person. Analyze the image and provide immediate, actionable directional advice. Identify obstacles and say "Go left", "Go right", "Stop", or "Walk forward". Mention the key obstacle if present (e.g. "Stop, car ahead"). Be extremely concise and urgent. Max 15 words.',
            ),
            DataPart('image/jpeg', imageBytes),
          ]),
        ];

        final response = await model.generateContent(content);
        if (response.text != null && response.text!.isNotEmpty) {
          print('Success with model: $modelName');
          return response.text;
        }
      } catch (e) {
        print('Failed with model $modelName: $e');
        // Continue to next model
      }
    }
    print('All Gemini models failed.');
    return null;
  }
}
