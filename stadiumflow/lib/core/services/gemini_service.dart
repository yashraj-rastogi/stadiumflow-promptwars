import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/assistant_models.dart';

final geminiServiceProvider = Provider((ref) => GeminiService());

class GeminiService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-pro',
      apiKey: const String.fromEnvironment('GEMINI_API_KEY'),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
      safetySettings: [
        SafetySetting(
          HarmCategory.harassment,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.hateSpeech,
          HarmBlockThreshold.medium,
        ),
      ],
    );
    // Seed the chat history with the system prompt as the first model turn
    _chatSession = _model.startChat(history: [
      Content.model([TextPart(_getSystemPrompt())]),
    ]);
  }

  String _getSystemPrompt() {
    return '''
You are StadiumFlow Assistant, an AI helper for stadium attendees.

Your capabilities:
1. Navigate users to facilities (food, restrooms, exits)
2. Provide real-time wait time information
3. Suggest optimal routes based on crowd density
4. Proactively warn about upcoming surges
5. Handle emergency situations calmly

Context you have access to:
- User's current location and seat
- Real-time crowd density by zone
- Queue wait times at all facilities
- Event schedule (halftime, breaks)
- Weather conditions

Response guidelines:
- Be concise and action-oriented
- Prioritize safety in emergencies
- Consider accessibility needs
- Use friendly, casual tone
- Provide specific directions

When asked for directions, respond in this JSON format:
{
  "intent": "navigate",
  "destination": "facility_id",
  "reason": "brief explanation"
}

When providing proactive suggestions, use:
{
  "intent": "suggest",
  "message": "suggestion text",
  "action": "optional_action"
}
''';
  }

  /// Send message with context
  Future<AssistantResponse> sendMessage({
    required String message,
    required UserContext context,
  }) async {
    try {
      // Build context-aware prompt
      final contextualPrompt = _buildContextualPrompt(message, context);

      // Send to Gemini
      final response = await _chatSession.sendMessage(
        Content.text(contextualPrompt),
      );

      final responseText = response.text ?? '';

      // Parse response
      return parseResponse(responseText);
    } catch (e) {
      return AssistantResponse(
        text: 'Sorry, I encountered an error. Please try again.',
        intent: AssistantIntent.error,
      );
    }
  }

  String _buildContextualPrompt(String message, UserContext context) {
    return '''
User Message: $message

Current Context:
- Location: ${context.currentZone}
- Seat: ${context.seatNumber}
- Time: ${context.currentTime}
- Event Status: ${context.eventStatus}

Crowd Density:
${context.crowdDensity.entries.map((e) => '- ${e.key}: ${(e.value * 100).toInt()}%').join('\n')}

Nearby Facilities:
${context.nearbyFacilities.map((f) => '- ${f.name} (${f.type.name}): ${f.waitTime} min wait').join('\n')}
''';
  }

  /// Parse a Gemini response string into an AssistantResponse.
  /// Made public (non-underscore) so it can be unit-tested.
  AssistantResponse parseResponse(String response) {
    // Try to parse JSON first
    try {
      final json = jsonDecode(response);
      return AssistantResponse.fromJson(json);
    } catch (e) {
      // Fallback to plain text
      return AssistantResponse(
        text: response,
        intent: AssistantIntent.chat,
      );
    }
  }

  /// Get proactive suggestions based on context
  Future<List<ProactiveSuggestion>> getProactiveSuggestions(
    UserContext context,
  ) async {
    final prompt = '''
Based on current context, provide 2-3 proactive suggestions:

Context:
- Time until halftime: ${context.timeUntilHalftime} minutes
- User's zone density: ${(context.currentZoneDensity * 100).toInt()}%
- Nearest restroom wait: ${context.nearestRestroomWait} minutes

Provide suggestions as JSON array:
[
  {
    "title": "short title",
    "message": "suggestion text",
    "action": "navigate_to_facility_id or null",
    "priority": "high/medium/low"
  }
]
''';

    try {
      final response = await _model.generateContent([
        Content.text(prompt),
      ]);

      final text = response.text ?? '[]';
      final List<dynamic> suggestions = jsonDecode(text);

      return suggestions
          .map((s) => ProactiveSuggestion.fromJson(s))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
