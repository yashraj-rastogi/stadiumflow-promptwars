import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/assistant_models.dart';
import '../../shared/models/venue_model.dart' show FacilityType;

/// Provides aggregated user context for the Gemini assistant.
///
/// Currently returns mock data so the chat UI works end-to-end
/// without requiring real Firestore crowd data (that comes Day 3–4).
final userContextProvider = FutureProvider<UserContext>((ref) async {
  // TODO: Replace with real data sources (location, venue, crowd)
  return UserContext(
    currentZone: 'Zone A',
    seatNumber: 'A-14',
    currentTime: DateTime.now(),
    eventStatus: 'In Progress',
    crowdDensity: {
      'Zone A': 0.45,
      'Zone B': 0.72,
      'Zone C': 0.30,
      'Zone D': 0.88,
    },
    nearbyFacilities: [
      FacilityInfo(
        id: 'food_court_1',
        name: 'Food Court North',
        type: FacilityType.food,
        waitTime: 8,
        distance: 120.0,
      ),
      FacilityInfo(
        id: 'restroom_a1',
        name: 'Restroom A1',
        type: FacilityType.restroom,
        waitTime: 3,
        distance: 50.0,
      ),
      FacilityInfo(
        id: 'merch_1',
        name: 'Merchandise Store',
        type: FacilityType.merchandise,
        waitTime: 12,
        distance: 200.0,
      ),
    ],
    timeUntilHalftime: 22,
    currentZoneDensity: 0.45,
    nearestRestroomWait: 3,
  );
});
