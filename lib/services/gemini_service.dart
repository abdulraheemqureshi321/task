import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class GeminiService {
  // 🔑 Your Gemini API key
  static const _apiKey  = 'AIzaSyAXfoTdYGdNoz293VZSB2Z1wo_3IZl_REc';

  // ← Changed to 2.5-flash — more stable free tier
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';
  
  // Prevents multiple requests firing at same time
  static bool _isRequesting = false;

  Future<String> summarize(String title, String description) async {

    // If another request is already running, wait for it
    while (_isRequesting) {
      await Future.delayed(const Duration(seconds: 1));
    }

    _isRequesting = true;

    try {
      final result = await _makeRequestWithRetry(title, description);
      return result;
    } finally {
      // Always release the lock even if error occurs
      _isRequesting = false;
    }
  }

  Future<String> _makeRequestWithRetry(String title, String description) async {
    const maxRetries = 3;
    int attempt = 0;

    while (attempt < maxRetries) {
      try {
        final result = await _makeRequest(title, description);
        return result; // ✅ success
      } catch (e) {
        final is429 = e.toString().contains('429');
        print("Error when click on button : "+e.toString());
        if (is429 && attempt < maxRetries - 1) {
          // Wait longer each retry: 10s, 20s, 30s
          final waitSeconds = 10 * (attempt + 1);
          print('Rate limited. Waiting ${waitSeconds}s before retry...');
          await Future.delayed(Duration(seconds: waitSeconds));
          attempt++;
        } else {
          rethrow; // not a 429 or out of retries
        }
      }
    }
    throw Exception('Failed after $maxRetries retries. Please try again later.');
  }

  Future<String> _makeRequest(String title, String description) async {
    final uri = Uri.parse('$_baseUrl?key=$_apiKey');

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Summarize this news article in 3 concise sentences:\n\nTitle: $title\n\nDescription: $description',
              }
            ]
          }
        ],
        'generationConfig': {
          'maxOutputTokens': 200, // ← reduced to be faster
          'temperature': 0.3,
        },
      }),
    );

    if (res.statusCode == 429) {
      throw Exception('429 - Rate limited');
    }

    if (res.statusCode != 200) {
      throw Exception('Gemini error: ${res.statusCode} — ${res.body}');
    }

    final data = jsonDecode(res.body);
    return data['candidates'][0]['content']['parts'][0]['text'] ?? 'No summary available.';
  }
}