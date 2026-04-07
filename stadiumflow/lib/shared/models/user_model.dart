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
