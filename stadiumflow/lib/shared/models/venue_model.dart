import 'package:cloud_firestore/cloud_firestore.dart';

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
