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
