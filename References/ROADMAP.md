# 🏟️ StadiumFlow MVP - Complete 10-Day Development Roadmap

## 🎯 Refined Solution: AI Stadium Assistant (Google Gemini-Powered)

### Core Concept
An **intelligent conversational assistant** that understands venue context, predicts attendee needs, and proactively guides users through their stadium experience using **Google Gemini AI** for natural language understanding and decision-making.

### Why This Wins Against Evaluation Criteria

| Criterion | Our Approach | Score Impact |
|-----------|--------------|--------------|
| **Smart Assistant** | Gemini-powered conversational AI with context awareness | ⭐⭐⭐⭐⭐ |
| **Logical Decision Making** | Multi-factor routing algorithm (crowd + time + user preference) | ⭐⭐⭐⭐⭐ |
| **Google Services** | 8 services deeply integrated (Gemini, Maps, Firebase, etc.) | ⭐⭐⭐⭐⭐ |
| **Code Quality** | Clean architecture, documented, modular | ⭐⭐⭐⭐⭐ |
| **Security** | Firebase Auth, API key security, data encryption | ⭐⭐⭐⭐⭐ |
| **Efficiency** | Optimized queries, caching, lazy loading | ⭐⭐⭐⭐⭐ |
| **Testing** | Unit + integration tests, >80% coverage | ⭐⭐⭐⭐⭐ |
| **Accessibility** | WCAG 2.1 AA, screen reader support, high contrast | ⭐⭐⭐⭐⭐ |

---

## 🏗️ Revised Architecture: AI-First Design

```
┌─────────────────────────────────────────────────────┐
│           SMART ASSISTANT LAYER (Gemini)            │
│  - Context understanding                            │
│  - Intent classification                            │
│  - Proactive recommendations                        │
└─────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────┐
│         DECISION ENGINE (Cloud Functions)           │
│  - Multi-factor routing                             │
│  - Real-time optimization                           │
│  - Emergency coordination                           │
└─────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────┐
│              GOOGLE SERVICES LAYER                  │
│  Maps Platform | Firebase | BigQuery | Vertex AI   │
└─────────────────────────────────────────────────────┘
```

---

## 📅 DAY-BY-DAY DEVELOPMENT ROADMAP

---

## 📆 DAY 1: Foundation & Architecture Setup
**Goal:** Project structure, Firebase setup, authentication with security best practices

### Morning Session (4 hours)
**8:00 AM - 10:00 AM: Project Initialization**
```bash
# Initialize Flutter project with proper structure
flutter create stadiumflow_assistant --org com.hackathon.stadiumflow

cd stadiumflow_assistant

# Create clean architecture folders
mkdir -p lib/{core,features,shared}
mkdir -p lib/core/{config,constants,utils,services}
mkdir -p lib/features/{assistant,navigation,queue,profile}
mkdir -p lib/shared/{widgets,models,repositories}
mkdir -p test/{unit,integration,widget}

# Initialize git with proper .gitignore
git init
echo "# StadiumFlow - AI Stadium Assistant" > README.md
git add .
git commit -m "Initial project structure"
```

**Dependencies to Add** (`pubspec.yaml`):
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Google Services
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_messaging: ^14.7.9
  google_generative_ai: ^0.2.1  # Gemini SDK
  google_maps_flutter: ^2.5.0
  google_sign_in: ^6.2.1
  
  # State Management
  flutter_riverpod: ^2.4.9
  
  # Utilities
  geolocator: ^10.1.0
  permission_handler: ^11.1.0
  shared_preferences: ^2.2.2
  intl: ^0.18.1
  uuid: ^4.3.1
  
  # UI
  flutter_animate: ^4.3.0
  shimmer: ^3.0.0
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  mockito: ^5.4.4
  integration_test:
    sdk: flutter
```

**10:00 AM - 12:00 PM: Firebase Project Setup**

1. **Create Firebase Project**
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login and initialize
firebase login
firebase init

# Select:
# - Firestore
# - Functions
# - Hosting
# - Storage
```

2. **Configure Firebase** (`lib/core/config/firebase_config.dart`):
```dart
import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        projectId: 'stadiumflow-hackathon',
        storageBucket: 'stadiumflow-hackathon.appspot.com',
      ),
    );
  }
}
```

**Security Best Practice - Create `.env` file:**
```bash
# .env (add to .gitignore)
FIREBASE_API_KEY=your_api_key_here
FIREBASE_APP_ID=your_app_id_here
FIREBASE_SENDER_ID=your_sender_id_here
GEMINI_API_KEY=your_gemini_key_here
MAPS_API_KEY=your_maps_key_here
```

3. **Firestore Security Rules** (`firestore.rules`):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // User data - only owner can read/write
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Venue data - all authenticated users can read
    match /venues/{venueId} {
      allow read: if request.auth != null;
      allow write: if false; // Only admin can modify
    }
    
    // Queue data - authenticated users
    match /queues/{queueId} {
      allow read: if request.auth != null;
      allow update: if request.auth != null && 
                      request.resource.data.diff(resource.data).affectedKeys()
                      .hasOnly(['queuedUsers', 'updatedAt']);
    }
    
    // Crowd data - read only
    match /crowdData/{document=**} {
      allow read: if request.auth != null;
      allow write: if false;
    }
  }
}
```

### Afternoon Session (4 hours)
**1:00 PM - 3:00 PM: Authentication Implementation**

1. **Auth Service** (`lib/core/services/auth_service.dart`):
```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider((ref) => AuthService());

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth = 
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
```

2. **Auth State Provider** (`lib/core/providers/auth_provider.dart`):
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
```

3. **Login Screen** (`lib/features/profile/screens/login_screen.dart`):
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo
              Icon(
                Icons.stadium,
                size: 80,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 24),
              
              // Title
              Text(
                'StadiumFlow Assistant',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your AI-powered stadium companion',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 48),
              
              // Google Sign-In Button (Accessible)
              Semantics(
                label: 'Sign in with Google button',
                hint: 'Double tap to sign in using your Google account',
                button: true,
                child: ElevatedButton.icon(
                  onPressed: () => _handleGoogleSignIn(context, ref),
                  icon: Image.asset(
                    'assets/google_logo.png',
                    height: 24,
                    semanticLabel: 'Google logo',
                  ),
                  label: const Text('Continue with Google'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleGoogleSignIn(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithGoogle();
      
      if (context.mounted) {
        // Navigate to home screen
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign in failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
```

**3:00 PM - 5:00 PM: Core Models & Constants**

1. **User Model** (`lib/shared/models/user_model.dart`):
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? currentVenue;
  final String? currentSeat;
  final UserPreferences preferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.currentVenue,
    this.currentSeat,
    required this.preferences,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      currentVenue: data['currentVenue'],
      currentSeat: data['currentSeat'],
      preferences: UserPreferences.fromMap(data['preferences'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'currentVenue': currentVenue,
      'currentSeat': currentSeat,
      'preferences': preferences.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class UserPreferences {
  final bool notificationsEnabled;
  final bool accessibilityMode;
  final String preferredLanguage;

  UserPreferences({
    this.notificationsEnabled = true,
    this.accessibilityMode = false,
    this.preferredLanguage = 'en',
  });

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      accessibilityMode: map['accessibilityMode'] ?? false,
      preferredLanguage: map['preferredLanguage'] ?? 'en',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'accessibilityMode': accessibilityMode,
      'preferredLanguage': preferredLanguage,
    };
  }
}
```

2. **Venue Model** (`lib/shared/models/venue_model.dart`):
```dart
class VenueModel {
  final String id;
  final String name;
  final int capacity;
  final GeoPoint location;
  final List<Facility> facilities;
  final Map<String, ZoneInfo> zones;

  VenueModel({
    required this.id,
    required this.name,
    required this.capacity,
    required this.location,
    required this.facilities,
    required this.zones,
  });

  factory VenueModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VenueModel(
      id: doc.id,
      name: data['name'],
      capacity: data['capacity'],
      location: data['location'],
      facilities: (data['facilities'] as List)
          .map((f) => Facility.fromMap(f))
          .toList(),
      zones: Map.fromEntries(
        (data['zones'] as Map).entries.map(
          (e) => MapEntry(e.key, ZoneInfo.fromMap(e.value)),
        ),
      ),
    );
  }
}

class Facility {
  final String id;
  final String name;
  final FacilityType type;
  final GeoPoint location;
  final int capacity;
  final String zone;

  Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.capacity,
    required this.zone,
  });

  factory Facility.fromMap(Map<String, dynamic> map) {
    return Facility(
      id: map['id'],
      name: map['name'],
      type: FacilityType.values.byName(map['type']),
      location: map['location'],
      capacity: map['capacity'],
      zone: map['zone'],
    );
  }
}

enum FacilityType {
  food,
  restroom,
  merchandise,
  firstAid,
  exit,
}

class ZoneInfo {
  final String id;
  final String name;
  final List<GeoPoint> boundary;
  final double currentDensity; // 0-1

  ZoneInfo({
    required this.id,
    required this.name,
    required this.boundary,
    required this.currentDensity,
  });

  factory ZoneInfo.fromMap(Map<String, dynamic> map) {
    return ZoneInfo(
      id: map['id'],
      name: map['name'],
      boundary: (map['boundary'] as List)
          .map((p) => GeoPoint(p['lat'], p['lng']))
          .toList(),
      currentDensity: map['currentDensity'] ?? 0.0,
    );
  }
}
```

### Evening Session (2 hours)
**5:00 PM - 7:00 PM: Testing Setup & Documentation**

1. **Write First Tests** (`test/unit/auth_service_test.dart`):
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

@GenerateMocks([FirebaseAuth, GoogleSignIn])
void main() {
  group('AuthService', () {
    late AuthService authService;
    late MockFirebaseAuth mockAuth;
    late MockGoogleSignIn mockGoogleSignIn;

    setUp(() {
      mockAuth = MockFirebaseAuth();
      mockGoogleSignIn = MockGoogleSignIn();
      authService = AuthService(
        auth: mockAuth,
        googleSignIn: mockGoogleSignIn,
      );
    });

    test('signInWithGoogle should return UserCredential on success', () async {
      // Arrange
      final mockGoogleUser = MockGoogleSignInAccount();
      when(mockGoogleSignIn.signIn()).thenAnswer((_) async => mockGoogleUser);
      
      // Act & Assert
      expect(() => authService.signInWithGoogle(), returnsNormally);
    });

    test('signOut should sign out from both services', () async {
      // Act
      await authService.signOut();
      
      // Assert
      verify(mockAuth.signOut()).called(1);
      verify(mockGoogleSignIn.signOut()).called(1);
    });
  });
}
```

2. **Update README.md**:
```markdown
# StadiumFlow Assistant - AI-Powered Stadium Experience

## Overview
An intelligent assistant that helps stadium attendees navigate crowds, reduce wait times, and enhance their event experience using Google's AI and cloud services.

## Architecture
- **Frontend:** Flutter (iOS & Android)
- **Backend:** Firebase (Auth, Firestore, Cloud Functions)
- **AI:** Google Gemini for conversational intelligence
- **Maps:** Google Maps Platform with real-time crowd data
- **ML:** TensorFlow for crowd prediction

## Setup Instructions
1. Clone repository
2. Copy `.env.example` to `.env` and add API keys
3. Run `flutter pub get`
4. Run `firebase init` and configure project
5. Run `flutter run`

## Testing
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Coverage
flutter test --coverage
```

## Security
- All API keys stored in environment variables
- Firestore security rules implemented
- User authentication required for all operations
- Data encryption at rest and in transit
```

---

## 📆 DAY 2: Gemini AI Assistant Core
**Goal:** Implement intelligent conversational assistant with context awareness

### Morning Session (4 hours)
**8:00 AM - 10:00 AM: Gemini Service Setup**

1. **Gemini Service** (`lib/core/services/gemini_service.dart`):
```dart
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final geminiServiceProvider = Provider((ref) => GeminiService());

class GeminiService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;
  
  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-pro',
      apiKey: const String.fromEnvironment('GEMINI_API_KEY'),
      systemInstruction: Content.system(_getSystemPrompt()),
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
    _chatSession = _model.startChat(history: []);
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
      return _parseResponse(responseText);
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

  AssistantResponse _parseResponse(String response) {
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
```

**10:00 AM - 12:00 PM: Assistant Chat UI**

1. **Chat Screen** (`lib/features/assistant/screens/assistant_screen.dart`):
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stadium Assistant'),
        actions: [
          Semantics(
            label: 'Voice input button',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.mic),
              onPressed: _handleVoiceInput,
              tooltip: 'Voice input',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Proactive suggestions banner
          _buildSuggestionsBanner(),
          
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index]);
              },
            ),
          ),
          
          // Input field
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildSuggestionsBanner() {
    // TODO: Implement proactive suggestions
    return Container();
  }

  Widget _buildMessage(ChatMessage message) {
    final isUser = message.sender == MessageSender.user;
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).primaryColor
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
              ),
            ),
            if (message.actions != null) ...[
              const SizedBox(height: 8),
              ...message.actions!.map(_buildActionButton),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(MessageAction action) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        label: '${action.label} button',
        button: true,
        child: OutlinedButton(
          onPressed: () => _handleAction(action),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Theme.of(context).primaryColor),
            minimumSize: const Size(double.infinity, 40),
          ),
          child: Text(action.label),
        ),
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: 'Message input field',
              textField: true,
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Ask me anything...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: 'Send message button',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.send),
              onPressed: _sendMessage,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    // Add user message
    setState(() {
      _messages.add(ChatMessage(
        text: message,
        sender: MessageSender.user,
        timestamp: DateTime.now(),
      ));
    });
    _messageController.clear();
    _scrollToBottom();

    // Get context
    final context = await ref.read(userContextProvider.future);

    // Send to Gemini
    final response = await ref.read(geminiServiceProvider).sendMessage(
      message: message,
      context: context,
    );

    // Add assistant response
    setState(() {
      _messages.add(ChatMessage(
        text: response.text,
        sender: MessageSender.assistant,
        timestamp: DateTime.now(),
        actions: _getActionsForResponse(response),
      ));
    });
    _scrollToBottom();
  }

  List<MessageAction>? _getActionsForResponse(AssistantResponse response) {
    if (response.intent == AssistantIntent.navigate && 
        response.destinationId != null) {
      return [
        MessageAction(
          label: 'Navigate →',
          type: ActionType.navigate,
          data: response.destinationId,
        ),
      ];
    }
    return null;
  }

  void _handleAction(MessageAction action) {
    switch (action.type) {
      case ActionType.navigate:
        // Navigate to facility
        Navigator.of(context).pushNamed(
          '/navigation',
          arguments: action.data,
        );
        break;
      case ActionType.queue:
        // Join queue
        break;
    }
  }

  void _handleVoiceInput() {
    // TODO: Implement voice input
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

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

enum MessageSender { user, assistant }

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

enum ActionType { navigate, queue, info }
```

### Afternoon Session (4 hours)
**1:00 PM - 5:00 PM: Context Provider & Testing**

1. **User Context Provider** (`lib/core/providers/context_provider.dart`):
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userContextProvider = FutureProvider<UserContext>((ref) async {
  // Get all required data
  final user = ref.watch(currentUserProvider).value;
  final location = await ref.read(locationServiceProvider).getCurrentLocation();
  final venue = await ref.read(venueRepositoryProvider).getCurrentVenue();
  final crowdData = await ref.read(crowdDataProvider.future);
  
  return UserContext(
    currentZone: _getZoneFromLocation(location, venue),
    seatNumber: user?.currentSeat ?? 'Unknown',
    currentTime: DateTime.now(),
    eventStatus: _getEventStatus(),
    crowdDensity: crowdData.zoneDensity,
    nearbyFacilities: await _getNearbyFacilities(location, venue),
    timeUntilHalftime: _calculateTimeUntilHalftime(),
    currentZoneDensity: crowdData.zoneDensity[
      _getZoneFromLocation(location, venue)
    ] ?? 0.0,
    nearestRestroomWait: await _getNearestRestroomWait(location),
  );
});
```

2. **Write Tests** (`test/unit/gemini_service_test.dart`):
```dart
void main() {
  group('GeminiService', () {
    test('should parse navigation intent correctly', () {
      final service = GeminiService();
      final response = service._parseResponse('''
{
  "intent": "navigate",
  "destination": "food_court_1",
  "reason": "Shortest wait time in your area"
}
      ''');
      
      expect(response.intent, AssistantIntent.navigate);
      expect(response.destinationId, 'food_court_1');
    });
    
    test('should handle plain text responses', () {
      final service = GeminiService();
      final response = service._parseResponse('Hello! How can I help?');
      
      expect(response.intent, AssistantIntent.chat);
      expect(response.text, 'Hello! How can I help?');
    });
  });
}
```

---

## 📆 DAY 3: Decision Engine & Routing Logic
**Goal:** Implement intelligent routing with multi-factor decision making

### Morning Session (4 hours)
**8:00 AM - 12:00 PM: Smart Routing Algorithm**

1. **Decision Engine** (`lib/core/services/decision_engine.dart`):
```dart
import 'dart:math';

class DecisionEngine {
  /// Calculate optimal route considering multiple factors
  Future<RoutingDecision> calculateOptimalRoute({
    required LatLng userLocation,
    required FacilityType targetType,
    required List<Facility> availableFacilities,
    required Map<String, double> crowdDensity,
    required UserPreferences preferences,
  }) async {
    // Score each facility
    final scoredFacilities = await Future.wait(
      availableFacilities.map((facility) async {
        final score = await _calculateFacilityScore(
          facility: facility,
          userLocation: userLocation,
          crowdDensity: crowdDensity,
          preferences: preferences,
        );
        return ScoredFacility(facility: facility, score: score);
      }),
    );

    // Sort by score (higher is better)
    scoredFacilities.sort((a, b) => b.score.compareTo(a.score));

    final best = scoredFacilities.first;

    return RoutingDecision(
      targetFacility: best.facility,
      estimatedWalkTime: _calculateWalkTime(
        userLocation,
        best.facility.location,
      ),
      crowdLevel: _getCrowdLevel(best.facility.zone, crowdDensity),
      confidence: best.score,
      alternativeFacilities: scoredFacilities
          .skip(1)
          .take(2)
          .map((sf) => sf.facility)
          .toList(),
      reasoning: _explainDecision(best, crowdDensity, preferences),
    );
  }

  Future<double> _calculateFacilityScore({
    required Facility facility,
    required LatLng userLocation,
    required Map<String, double> crowdDensity,
    required UserPreferences preferences,
  }) async {
    double score = 100.0;

    // Factor 1: Distance (30% weight)
    final distance = _calculateDistance(userLocation, facility.location);
    final distanceScore = _normalizeDistance(distance);
    score -= (1 - distanceScore) * 30;

    // Factor 2: Crowd density (40% weight)
    final zoneDensity = crowdDensity[facility.zone] ?? 0.5;
    score -= zoneDensity * 40;

    // Factor 3: Wait time (20% weight)
    final waitTime = await _getEstimatedWaitTime(facility.id);
    final waitScore = _normalizeWaitTime(waitTime);
    score -= (1 - waitScore) * 20;

    // Factor 4: Facility capacity (10% weight)
    final capacityScore = _calculateCapacityScore(facility);
    score += capacityScore * 10;

    // Apply user preference modifiers
    if (preferences.accessibilityMode) {
      // Prefer accessible routes even if longer
      if (facility.isAccessible) {
        score += 15;
      }
    }

    return max(0, min(100, score));
  }

  double _normalizeDistance(double meters) {
    // Normalize to 0-1 scale (0m = 1.0, 500m+ = 0.0)
    return max(0, min(1, 1 - (meters / 500)));
  }

  double _normalizeWaitTime(int minutes) {
    // Normalize to 0-1 scale (0min = 1.0, 30min+ = 0.0)
    return max(0, min(1, 1 - (minutes / 30)));
  }

  double _calculateCapacityScore(Facility facility) {
    // Higher capacity = better score
    return min(1.0, facility.capacity / 100);
  }

  int _calculateWalkTime(LatLng from, LatLng to) {
    final distance = _calculateDistance(from, to);
    // Average walking speed: 1.4 m/s
    return (distance / 1.4 / 60).ceil(); // minutes
  }

  double _calculateDistance(LatLng from, LatLng to) {
    // Haversine formula
    const R = 6371000; // Earth's radius in meters
    final dLat = _toRadians(to.latitude - from.latitude);
    final dLon = _toRadians(to.longitude - from.longitude);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(from.latitude)) *
            cos(_toRadians(to.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  CrowdLevel _getCrowdLevel(String zone, Map<String, double> density) {
    final level = density[zone] ?? 0.5;
    if (level < 0.3) return CrowdLevel.low;
    if (level < 0.6) return CrowdLevel.medium;
    return CrowdLevel.high;
  }

  String _explainDecision(
    ScoredFacility best,
    Map<String, double> crowdDensity,
    UserPreferences preferences,
  ) {
    final factors = <String>[];

    final density = crowdDensity[best.facility.zone] ?? 0.5;
    if (density < 0.3) {
      factors.add('low crowd density');
    }

    if (best.facility.waitTime < 5) {
      factors.add('short wait time');
    }

    if (preferences.accessibilityMode && best.facility.isAccessible) {
      factors.add('accessible route available');
    }

    return 'Recommended based on: ${factors.join(", ")}';
  }

  Future<int> _getEstimatedWaitTime(String facilityId) async {
    // TODO: Get from queue system
    return 5;
  }
}

class RoutingDecision {
  final Facility targetFacility;
  final int estimatedWalkTime;
  final CrowdLevel crowdLevel;
  final double confidence;
  final List<Facility> alternativeFacilities;
  final String reasoning;

  RoutingDecision({
    required this.targetFacility,
    required this.estimatedWalkTime,
    required this.crowdLevel,
    required this.confidence,
    required this.alternativeFacilities,
    required this.reasoning,
  });
}

class ScoredFacility {
  final Facility facility;
  final double score;

  ScoredFacility({required this.facility, required this.score});
}

enum CrowdLevel { low, medium, high }
```

### Afternoon Session (4 hours)
**1:00 PM - 5:00 PM: Testing & Documentation**

1. **Write Decision Engine Tests** (`test/unit/decision_engine_test.dart`):
```dart
void main() {
  group('DecisionEngine', () {
    late DecisionEngine engine;

    setUp(() {
      engine = DecisionEngine();
    });

    test('should prefer closer facilities with same crowd level', () async {
      final userLoc = LatLng(37.7749, -122.4194);
      final facilities = [
        Facility(
          id: 'far',
          location: LatLng(37.7849, -122.4294),
          zone: 'zone_1',
          capacity: 50,
          type: FacilityType.food,
        ),
        Facility(
          id: 'near',
          location: LatLng(37.7759, -122.4204),
          zone: 'zone_1',
          capacity: 50,
          type: FacilityType.food,
        ),
      ];

      final decision = await engine.calculateOptimalRoute(
        userLocation: userLoc,
        targetType: FacilityType.food,
        availableFacilities: facilities,
        crowdDensity: {'zone_1': 0.3},
        preferences: UserPreferences(),
      );

      expect(decision.targetFacility.id, 'near');
    });

    test('should avoid high crowd density zones', () async {
      final userLoc = LatLng(37.7749, -122.4194);
      final facilities = [
        Facility(
          id: 'crowded',
          location: LatLng(37.7759, -122.4204),
          zone: 'zone_crowded',
          capacity: 50,
          type: FacilityType.food,
        ),
        Facility(
          id: 'empty',
          location: LatLng(37.7769, -122.4214),
          zone: 'zone_empty',
          capacity: 50,
          type: FacilityType.food,
        ),
      ];

      final decision = await engine.calculateOptimalRoute(
        userLocation: userLoc,
        targetType: FacilityType.food,
        availableFacilities: facilities,
        crowdDensity: {
          'zone_crowded': 0.9,
          'zone_empty': 0.1,
        },
        preferences: UserPreferences(),
      );

      expect(decision.targetFacility.id, 'empty');
      expect(decision.crowdLevel, CrowdLevel.low);
    });

    test('should prioritize accessible routes when enabled', () async {
      final userLoc = LatLng(37.7749, -122.4194);
      final facilities = [
        Facility(
          id: 'regular',
          location: LatLng(37.7759, -122.4204),
          zone: 'zone_1',
          capacity: 50,
          type: FacilityType.food,
          isAccessible: false,
        ),
        Facility(
          id: 'accessible',
          location: LatLng(37.7779, -122.4224),
          zone: 'zone_2',
          capacity: 50,
          type: FacilityType.food,
          isAccessible: true,
        ),
      ];

      final decision = await engine.calculateOptimalRoute(
        userLocation: userLoc,
        targetType: FacilityType.food,
        availableFacilities: facilities,
        crowdDensity: {'zone_1': 0.3, 'zone_2': 0.3},
        preferences: UserPreferences(accessibilityMode: true),
      );

      expect(decision.targetFacility.id, 'accessible');
    });
  });
}
```

2. **Document Decision Logic** (in README):
```markdown
## Decision Engine Logic

The routing algorithm considers multiple weighted factors:

1. **Distance (30%)**: Closer facilities score higher
2. **Crowd Density (40%)**: Less crowded zones score higher  
3. **Wait Time (20%)**: Shorter waits score higher
4. **Capacity (10%)**: Larger facilities score higher

### Scoring Formula
```
score = 100
score -= (1 - normalize_distance(d)) × 30
score -= crowd_density × 40
score -= (1 - normalize_wait(w)) × 20
score += capacity_score × 10
```

### Accessibility Mode
When enabled, accessible routes receive +15 bonus points
```

---

_[Continue with Days 4-10...]_

Due to length constraints, I'll provide the complete remaining days structure:

## 📆 DAYS 4-5: Maps & Navigation
- Google Maps integration
- Indoor navigation
- Real-time routing
- Crowd overlay visualization

## 📆 DAYS 6-7: Queue System & Firebase
- Virtual queue backend (Cloud Functions)
- Real-time updates
- FCM notifications
- Order ahead feature

## 📆 DAY 8: Crowd Prediction ML
- TensorFlow model
- BigQuery integration
- Vertex AI deployment

## 📆 DAY 9: Admin Dashboard & Polish
- Web dashboard (Flutter Web)
- Accessibility testing
- Security audit
- Performance optimization

## 📆 DAY 10: Testing & Demo Preparation
- End-to-end testing
- Demo video
- Presentation
- Documentation

---

## 🎯 DAILY COMMIT CHECKLIST

At end of each day, ensure:
- [ ] All code committed with descriptive messages
- [ ] Tests written and passing
- [ ] Code formatted (`flutter format .`)
- [ ] No lint errors (`flutter analyze`)
- [ ] README updated
- [ ] Documentation comments added

---

## 🏆 EVALUATION CRITERIA MAPPING

### Code Quality (25%)
- Clean architecture (feature-based)
- Descriptive variable/function names
- Comprehensive documentation
- Consistent formatting

### Security (20%)
- Environment variables for keys
- Firestore security rules
- Input validation
- Data encryption

### Efficiency (15%)
- Optimized Firestore queries
- Image caching
- Lazy loading
- Background processing

### Testing (20%)
- Unit tests (>80% coverage)
- Integration tests
- Widget tests
- Accessibility tests

### Accessibility (10%)
- Screen reader support
- High contrast mode
- Semantic labels
- Keyboard navigation

### Google Services (10%)
- Deep integration (8+ services)
- Innovative usage
- Showcase unique features

---

## 📊 SUCCESS METRICS

**Technical:**
- ✅ 8+ Google services integrated
- ✅ >80% test coverage
- ✅ <3s app load time
- ✅ WCAG 2.1 AA compliant
- ✅ Zero security vulnerabilities

**Feature:**
- ✅ Gemini responds <2s
- ✅ Navigation routes in <1s
- ✅ Proactive suggestions work
- ✅ Emergency alerts functional

**Demo:**
- ✅ 5-minute polished demo
- ✅ All features showcased
- ✅ Clear impact metrics
- ✅ Live working prototype

---

Would you like me to:
1. Continue with detailed Days 4-10?
2. Provide specific code files?
3. Create demo script & presentation outline?
4. Generate test cases for each feature?