import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiService {
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  
  final GenerativeModel _model;

  AiService() : _model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: _apiKey,
  );

  Future<String> generateText(String prompt) async {
    try {
      if (_apiKey.isEmpty) {
        return "Please configure your Gemini API Key in .env file.";
      }
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? "No response from AI.";
    } catch (e) {
      return "AI Error: $e";
    }
  }

  Future<String> generateProductDescription(String productName, List<String> features) async {
    final prompt = "Generate a professional, SEO-friendly product description for a product named '$productName' with these features: ${features.join(', ')}. Use a friendly and persuasive tone.";
    return generateText(prompt);
  }

  Future<String> generateMarketingCaption(String productName, String platform) async {
    final prompt = "Create an engaging marketing caption for $platform to sell '$productName'. Include relevant emojis and hashtags.";
    return generateText(prompt);
  }

  Future<String> analyzeSalesReport(String data) async {
    final prompt = "Analyze the following sales data and provide key insights, trends, and 3 actionable recommendations for business growth: $data";
    return generateText(prompt);
  }
}
