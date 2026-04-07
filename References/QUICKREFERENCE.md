# ⚡ StadiumFlow - Quick Reference Card

## 🎯 DAILY OBJECTIVES AT A GLANCE

| Day | Primary Goal | Must Complete | Success Check |
|-----|--------------|---------------|---------------|
| 1 | Foundation | Firebase + Auth + Models | Login works, tests pass |
| 2 | AI Core | Gemini service + Chat UI | Assistant responds |
| 3 | Smart Routing | Decision engine + Tests | Routes calculated |
| 4 | Maps | Google Maps + Navigation | Map shows, markers work |
| 5 | Crowd Data | Real-time sync + Heatmap | Overlay displays |
| 6-7 | Queue System | Cloud Functions + UI | Can join/leave queue |
| 8 | ML Model | TensorFlow + Vertex AI | Predictions generated |
| 9 | Dashboard | Admin panel + Polish | Dashboard works |
| 10 | Demo Prep | Testing + Video + Slides | Ready to present |

---

## 🔧 ESSENTIAL CODE SNIPPETS

### Quick Firebase Query
```dart
// Get real-time updates
final stream = FirebaseFirestore.instance
  .collection('crowdData')
  .doc(venueId)
  .snapshots();

// One-time fetch
final doc = await FirebaseFirestore.instance
  .collection('venues')
  .doc(venueId)
  .get();

final data = doc.data()!;
```

### Gemini API Call
```dart
final model = GenerativeModel(
  model: 'gemini-1.5-pro',
  apiKey: apiKey,
);

final response = await model.generateContent([
  Content.text(prompt),
]);

final text = response.text;
```

### Maps Marker
```dart
final marker = Marker(
  markerId: MarkerId('id'),
  position: LatLng(lat, lng),
  infoWindow: InfoWindow(title: 'Title'),
  onTap: () => print('Tapped'),
);
```

### Cloud Function Call
```dart
final functions = FirebaseFunctions.instance;
final result = await functions
  .httpsCallable('functionName')
  .call({'param': value});

final data = result.data;
```

### Test Template
```dart
void main() {
  group('FeatureName', () {
    late ServiceClass service;

    setUp(() {
      service = ServiceClass();
    });

    test('should do something', () {
      // Arrange
      final input = 'test';
      
      // Act
      final result = service.method(input);
      
      // Assert
      expect(result, expectedValue);
    });
  });
}
```

---

## 🚨 TROUBLESHOOTING GUIDE

### Problem: "API key not found"
```bash
# Check .env file exists
cat .env

# Ensure keys are loaded
flutter run --dart-define-from-file=.env

# Or add to launch.json (VS Code):
"args": ["--dart-define-from-file=.env"]
```

### Problem: "Firebase not initialized"
```dart
// Ensure this runs before runApp()
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
```

### Problem: "Location permission denied"
```dart
// Request permission first
LocationPermission permission = await Geolocator.requestPermission();

// Add to AndroidManifest.xml:
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>

// Add to Info.plist (iOS):
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to navigate</string>
```

### Problem: "Cloud Function not found"
```bash
# Deploy functions
cd functions
firebase deploy --only functions

# Check deployment
firebase functions:list

# View logs
firebase functions:log
```

### Problem: "Tests failing"
```bash
# Generate mocks
flutter pub run build_runner build

# Run specific test
flutter test test/unit/service_test.dart

# Run with coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Problem: "Map not showing"
1. Check API key is valid in Google Cloud Console
2. Enable required APIs (Maps SDK, Places)
3. Check API restrictions (remove for testing)
4. Add API key to AndroidManifest and Info.plist

### Problem: "Build fails"
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub upgrade
flutter run

# Check Flutter doctor
flutter doctor -v
```

---

## ⚡ SPEED COMMANDS

### New Feature
```bash
mkdir -p lib/features/feature_name/{screens,widgets,providers}
touch lib/features/feature_name/screens/main_screen.dart
touch lib/features/feature_name/providers/provider.dart
```

### New Test
```bash
mkdir -p test/unit/feature_name
touch test/unit/feature_name/service_test.dart
```

### Git Workflow
```bash
# Start of day
git pull origin main

# End of day
git add .
git commit -m "Day X: Feature completed - description"
git push origin main

# Quick save
git add .
git commit -m "WIP: checkpoint"
```

### Firebase Commands
```bash
# Deploy everything
firebase deploy

# Deploy specific
firebase deploy --only firestore:rules
firebase deploy --only functions
firebase deploy --only hosting

# Test rules locally
firebase emulators:start

# View logs
firebase functions:log --limit 50
```

### Flutter Commands
```bash
# Run app
flutter run

# Run on specific device
flutter devices
flutter run -d device_id

# Hot reload (when running)
# Press 'r' in terminal

# Release build
flutter build apk --release
flutter build ios --release

# Check code
flutter analyze
flutter format .
flutter test
```

---

## 📱 DEMO DEVICE SETUP

### Phone Checklist
- [ ] Brightness: 100%
- [ ] Do Not Disturb: ON
- [ ] WiFi: Connected
- [ ] Battery: Charged
- [ ] Demo venue: Selected
- [ ] Demo user: Logged in
- [ ] Notifications: Enabled for FCM

### Laptop Checklist
- [ ] Presentation: Open
- [ ] Browser: Admin dashboard loaded
- [ ] Code editor: Open to key files
- [ ] Terminal: Ready for commands
- [ ] Screen recording: Stopped
- [ ] Notifications: OFF

### Pre-Demo Test
```bash
# 30 minutes before
1. Login to app
2. Check map loads
3. Ask assistant a question
4. Join a queue
5. Trigger notification
6. Check admin dashboard
7. Take deep breath
```

---

## 🎯 EVALUATION CHECKLIST

### Code Quality ✅
- [ ] Clean folder structure
- [ ] Meaningful variable names
- [ ] Function documentation
- [ ] No commented-out code
- [ ] Consistent formatting
- [ ] No TODO comments in final code

### Security ✅
- [ ] No hardcoded API keys
- [ ] .env in .gitignore
- [ ] Firestore rules deployed
- [ ] Input validation everywhere
- [ ] Try-catch on async calls
- [ ] Error messages don't leak info

### Testing ✅
- [ ] >80% coverage
- [ ] All tests passing
- [ ] Unit tests for services
- [ ] Integration tests for flows
- [ ] Widget tests for UI
- [ ] No skipped tests

### Accessibility ✅
- [ ] Semantic labels on buttons
- [ ] Text fields marked as textField
- [ ] Images have semanticLabel
- [ ] Buttons have onPressed
- [ ] High contrast works
- [ ] Screen reader tested

### Google Services ✅
- [ ] Gemini: Deep integration
- [ ] Firebase: Auth + Firestore + Functions + FCM
- [ ] Maps: SDK + Directions + Places
- [ ] Vertex AI: Model deployed
- [ ] BigQuery: Data pipeline
- [ ] Cloud Run: If needed

---

## 💡 PRO TIPS

### Time Management
- **Morning:** New features
- **Afternoon:** Testing & documentation
- **Evening:** Commit & plan next day
- Take 10-min breaks every 90 minutes

### When Stuck
1. Read error message carefully
2. Check Flutter docs
3. Search Stack Overflow
4. Ask Gemini for code help
5. Move to next task, come back later

### Code Organization
```
lib/
├── core/              # Shared services
│   ├── services/      # Firebase, Gemini, Maps
│   └── providers/     # Global providers
├── features/          # Feature modules
│   ├── assistant/     # AI chat
│   ├── navigation/    # Maps & routing
│   └── queue/         # Virtual queue
├── shared/            # Shared code
│   ├── models/        # Data models
│   ├── widgets/       # Reusable widgets
│   └── utils/         # Helper functions
└── main.dart
```

### Git Messages
- ✅ "Add Gemini integration with context awareness"
- ✅ "Fix navigation route calculation bug"
- ✅ "Implement queue join/leave functionality"
- ❌ "Update"
- ❌ "Fix bug"
- ❌ "WIP"

### Documentation
Every public function needs:
```dart
/// Brief description of what this does.
///
/// [param1]: Description of first parameter
/// [param2]: Description of second parameter
///
/// Returns description of return value.
///
/// Throws [ExceptionType] if error condition.
///
/// Example:
/// ```dart
/// final result = await service.method('value');
/// ```
FutureType method(Type param1, Type param2) async {
  // Implementation
}
```

---

## 🎬 DEMO DAY SCHEDULE

### 2 Hours Before
- [ ] Full device charge
- [ ] Test complete flow 3x
- [ ] Review script
- [ ] Check presentation
- [ ] Backup video ready

### 1 Hour Before
- [ ] Arrive at venue
- [ ] Test projector
- [ ] Connect devices
- [ ] Close extra apps
- [ ] Bathroom break
- [ ] Relax

### 30 Minutes Before
- [ ] Load presentation
- [ ] Open app to home screen
- [ ] Open admin dashboard
- [ ] Put phone in airplane + WiFi
- [ ] Final script review

### 10 Minutes Before
- [ ] Deep breaths
- [ ] Positive self-talk
- [ ] Smile
- [ ] You've got this!

### During Demo
- Speak clearly
- Make eye contact
- Show enthusiasm
- Don't rush
- Handle glitches gracefully

### After Demo
- Thank judges
- Answer questions confidently
- Get feedback
- Network
- Celebrate!

---

## 📞 QUICK HELP

### Flutter Issues
- Docs: https://docs.flutter.dev
- Packages: https://pub.dev

### Firebase Issues  
- Docs: https://firebase.google.com/docs
- Console: https://console.firebase.google.com

### Gemini Issues
- Docs: https://ai.google.dev/docs
- API: https://aistudio.google.com

### Maps Issues
- Docs: https://developers.google.com/maps
- Console: https://console.cloud.google.com

### Emergency Contact
- Check Stack Overflow
- Search GitHub Issues
- Ask in Flutter Discord
- Use Gemini to debug

---

## 🏆 MOTIVATION

### When Tired
"This is temporary. The achievement is permanent."

### When Stuck
"Every expert was once a beginner who didn't give up."

### When Doubting
"You've already built X, Y, Z. You can do this."

### Before Demo
"I know my project inside out. Time to show them."

### Final Reminder
**You're building something genuinely impressive.**
**Follow the plan.**
**Trust your preparation.**
**You've got this!** 🚀

---

## ✅ DAILY END-OF-DAY CHECKLIST

```bash
# 1. Run checks
flutter analyze
flutter format .
flutter test

# 2. Commit code
git add .
git commit -m "Day X: [what you built]"
git push

# 3. Update progress
echo "✅ Day X complete" >> PROGRESS.md
echo "Tomorrow: [next day's goal]" >> PROGRESS.md

# 4. Rest
# Close laptop
# Get sleep
# Come back fresh
```

---

**Print this reference card and keep it nearby during development!** 📋