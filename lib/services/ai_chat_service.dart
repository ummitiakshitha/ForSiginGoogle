import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/campus_place.dart';
import '../models/event_today.dart';

/// ──────────────────────────────────────────────
///  AI CHAT SERVICE — OpenRouter / Gemini
/// ──────────────────────────────────────────────

class AIChatService {
  /// Sends a user message with campus context to the AI and returns the reply.
  Future<String> sendMessage({
    required String userMessage,
    required double userLat,
    required double userLng,
    required List<CampusPlace> campusPlaces,
    required List<EventToday> events,
  }) async {
    // Build context string
    final placesInfo = campusPlaces
        .map((p) =>
            '${p.name} (${p.type}) at lat:${p.latitude}, lng:${p.longitude}')
        .join('\n');

    final eventsInfo = events.isNotEmpty
        ? events
            .map((e) => '${e.eventName} at ${e.locationName} (${e.time})')
            .join('\n')
        : 'No events scheduled today.';

    final systemPrompt = '''
You are Campus Helper AI, a friendly assistant for college students.
You help students navigate their campus and answer questions about locations, events, and directions.

Current user location: lat=$userLat, lng=$userLng

Campus Places:
$placesInfo

Today's Events:
$eventsInfo

When answering:
- Give concise, helpful directions
- Reference specific campus place names
- If asked about distance, give approximate walking time (assume 80m/min walking speed)
- Be friendly and encouraging for new students
''';

    try {
      final response = await http.post(
        Uri.parse(AppConstants.openRouterBaseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConstants.openRouterApiKey}',
        },
        body: jsonEncode({
          'model': AppConstants.openRouterModel,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userMessage},
          ],
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? 'No response.';
      } else {
        return 'Sorry, I could not process your request right now. (${response.statusCode})';
      }
    } catch (e) {
      return 'Error connecting to AI service. Please try again later.';
    }
  }
}
