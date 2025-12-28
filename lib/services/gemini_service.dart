import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';


class GeminiHealthAssistant {
  final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  Future<String> getHealthResponse(String userMessage) async {
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey",
    );

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """You are a warm, friendly health assistant. Respond naturally and conversationally.

Guidelines:
• Be friendly and approachable in your tone
• Keep responses concise (2-3 sentences)
• Provide general health information only
• Do not diagnose or prescribe
• If greeting, respond warmly
• For non-health topics, gently redirect to health

Most important: Sound like a caring friend who knows about health!

User: "$userMessage"

Your response:"""
                }
              ]
            }
          ],
          "generationConfig": {
            "temperature": 0.8, // Increased for more varied responses
            "maxOutputTokens": 450, // Slightly more for natural flow
            "topP": 0.9, // Allows more creative responses
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String aiText = data["candidates"][0]["content"]["parts"][0]["text"];

        // Simple cleanup - just trim whitespace
        return aiText.trim();
      } else {
        print("API Error ${response.statusCode}: ${response.body}");
        return "Hmm, I'm having a little trouble right now. Could you try again in a moment?";
      }
    } catch (e) {
      print("Network error: $e");
      return "Looks like there's a connection issue. Please check your internet and try again!";
    }
  }
}