import 'package:flutter_test/flutter_test.dart';

import 'package:stadiumflow_assistant/core/services/gemini_service.dart';
import 'package:stadiumflow_assistant/shared/models/assistant_models.dart';

void main() {
  late GeminiService service;

  setUp(() {
    service = GeminiService();
  });

  group('GeminiService.parseResponse', () {
    test('should parse navigation intent correctly', () {
      final response = service.parseResponse('''
{
  "intent": "navigate",
  "destination": "food_court_1",
  "reason": "Shortest wait time in your area"
}
      ''');

      expect(response.intent, AssistantIntent.navigate);
      expect(response.destinationId, 'food_court_1');
      expect(response.text, 'Shortest wait time in your area');
    });

    test('should parse suggest intent correctly', () {
      final response = service.parseResponse('''
{
  "intent": "suggest",
  "message": "Head to the restroom now before halftime rush!",
  "action": "navigate_to_restroom_a1"
}
      ''');

      expect(response.intent, AssistantIntent.suggest);
      expect(response.text, 'Head to the restroom now before halftime rush!');
      expect(response.actionData, 'navigate_to_restroom_a1');
    });

    test('should handle plain text responses', () {
      final response = service.parseResponse('Hello! How can I help?');

      expect(response.intent, AssistantIntent.chat);
      expect(response.text, 'Hello! How can I help?');
    });

    test('should fallback to chat intent on malformed JSON', () {
      final response = service.parseResponse('{ broken json here');

      expect(response.intent, AssistantIntent.chat);
      expect(response.text, '{ broken json here');
    });
  });

  group('AssistantIntent.fromString', () {
    test('should parse known intents', () {
      expect(AssistantIntent.fromString('navigate'), AssistantIntent.navigate);
      expect(AssistantIntent.fromString('suggest'), AssistantIntent.suggest);
      expect(AssistantIntent.fromString('emergency'), AssistantIntent.emergency);
    });

    test('should default to chat for unknown intents', () {
      expect(AssistantIntent.fromString('unknown'), AssistantIntent.chat);
      expect(AssistantIntent.fromString(''), AssistantIntent.chat);
    });
  });

  group('SuggestionPriority.fromString', () {
    test('should parse known priorities', () {
      expect(SuggestionPriority.fromString('high'), SuggestionPriority.high);
      expect(SuggestionPriority.fromString('low'), SuggestionPriority.low);
    });

    test('should default to medium for unknown', () {
      expect(SuggestionPriority.fromString('urgent'), SuggestionPriority.medium);
    });
  });
}
