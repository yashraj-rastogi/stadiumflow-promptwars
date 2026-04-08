import '../../shared/models/venue_model.dart' show FacilityType;

// ──────────────────────────────────────────────────────
// User Context — aggregated state passed to Gemini
// ──────────────────────────────────────────────────────

class UserContext {
  final String currentZone;
  final String seatNumber;
  final DateTime currentTime;
  final String eventStatus;
  final Map<String, double> crowdDensity;
  final List<FacilityInfo> nearbyFacilities;
  final int timeUntilHalftime;
  final double currentZoneDensity;
  final int nearestRestroomWait;

  UserContext({
    required this.currentZone,
    required this.seatNumber,
    required this.currentTime,
    required this.eventStatus,
    required this.crowdDensity,
    required this.nearbyFacilities,
    required this.timeUntilHalftime,
    required this.currentZoneDensity,
    required this.nearestRestroomWait,
  });
}

// ──────────────────────────────────────────────────────
// Facility Info — lightweight facility for context
// ──────────────────────────────────────────────────────

class FacilityInfo {
  final String id;
  final String name;
  final FacilityType type;
  final int waitTime;
  final double distance;

  FacilityInfo({
    required this.id,
    required this.name,
    required this.type,
    required this.waitTime,
    required this.distance,
  });
}

// ──────────────────────────────────────────────────────
// Assistant Response — parsed Gemini output
// ──────────────────────────────────────────────────────

class AssistantResponse {
  final String text;
  final AssistantIntent intent;
  final String? destinationId;
  final String? actionData;

  AssistantResponse({
    required this.text,
    required this.intent,
    this.destinationId,
    this.actionData,
  });

  factory AssistantResponse.fromJson(Map<String, dynamic> json) {
    return AssistantResponse(
      text: json['message'] ?? json['reason'] ?? '',
      intent: AssistantIntent.fromString(json['intent'] ?? 'chat'),
      destinationId: json['destination'],
      actionData: json['action'],
    );
  }
}

// ──────────────────────────────────────────────────────
// Proactive Suggestion
// ──────────────────────────────────────────────────────

class ProactiveSuggestion {
  final String title;
  final String message;
  final String? action;
  final SuggestionPriority priority;

  ProactiveSuggestion({
    required this.title,
    required this.message,
    this.action,
    required this.priority,
  });

  factory ProactiveSuggestion.fromJson(Map<String, dynamic> json) {
    return ProactiveSuggestion(
      title: json['title'],
      message: json['message'],
      action: json['action'],
      priority: SuggestionPriority.fromString(json['priority']),
    );
  }
}

// ──────────────────────────────────────────────────────
// Chat Message — used by the chat UI
// ──────────────────────────────────────────────────────

class ChatMessage {
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final List<MessageAction>? actions;

  ChatMessage({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.actions,
  });
}

class MessageAction {
  final String label;
  final ActionType type;
  final String? data;

  MessageAction({
    required this.label,
    required this.type,
    this.data,
  });
}

// ──────────────────────────────────────────────────────
// Enums
// ──────────────────────────────────────────────────────

enum AssistantIntent {
  navigate,
  suggest,
  chat,
  queue,
  emergency,
  error;

  static AssistantIntent fromString(String value) {
    return AssistantIntent.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AssistantIntent.chat,
    );
  }
}

enum SuggestionPriority {
  high,
  medium,
  low;

  static SuggestionPriority fromString(String value) {
    return SuggestionPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SuggestionPriority.medium,
    );
  }
}

enum MessageSender { user, assistant }

enum ActionType { navigate, queue, info }
