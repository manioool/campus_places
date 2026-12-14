import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_places/models/place.dart';

/// Handles saving and loading campus places locally using SharedPreferences.
class PlaceStorageService {
  static const String _placesKey = 'campus_places_items_v1';
  static const String _seededKey = 'campus_places_seeded_v1';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  /// Default IIUM Gombak campus spots loaded on the very first app launch.
  static final List<Place> _initialPlaces = [
    const Place(
      id: 1,
      name: 'KICT Student Lounge & Cafe Area',
      category: 'Study Areas',
      building: 'KICT',
      location: 'KICT Complex, Near Gate 2',
      rating: 4.8,
      notes: 'Convenient study and discussion spot near KOE and KAED.',
      isFavourite: true,
    ),
    const Place(
      id: 2,
      name: 'IIUM Central Library Quiet Zone',
      category: 'Study Areas',
      building: 'Library',
      location: 'Main Campus Core, Near Mosque & IRK',
      rating: 4.7,
      notes: 'Ideal for quiet revision, assignments, and group research.',
      isFavourite: true,
    ),
    const Place(
      id: 3,
      name: 'Sultan Haji Ahmad Shah Mosque Courtyard',
      category: 'Prayer & Rest',
      building: 'Mosque',
      location: 'Central Campus, Between Main Audi & Library',
      rating: 4.9,
      notes: 'Peaceful rest and prayer area between classes.',
      isFavourite: true,
    ),
    const Place(
      id: 4,
      name: 'Mahallah Salahuddin & Sumayyah Spot',
      category: 'Cafes',
      building: 'Mahallah Salahuddin',
      location: 'Upper Mahallah Zone, Near Female Sport Complex',
      rating: 4.3,
      notes: 'Handy food and hangout spot around the mahallahs.',
      isFavourite: false,
    ),
    const Place(
      id: 5,
      name: 'IIUM Stadium & Sport Complex',
      category: 'Recreation',
      building: 'Stadium',
      location: 'East Zone, Near Male Sport Complex & Gate 3',
      rating: 4.4,
      notes: 'Great for evening jogging, sports, and recreation.',
      isFavourite: false,
    ),
  ];

  /// Loads saved places from device storage, seeding starter data on first run.
  Future<List<Place>> loadPlaces() async {
    final bool alreadySeeded = await _prefs.getBool(_seededKey) ?? false;
    final String? rawJson = await _prefs.getString(_placesKey);

    if (!alreadySeeded && rawJson == null) {
      await savePlaces(_initialPlaces);
      await _prefs.setBool(_seededKey, true);
      return List<Place>.from(_initialPlaces);
    }

    if (rawJson == null || rawJson.isEmpty) {
      return <Place>[];
    }

    return Place.decodeList(rawJson);
  }

  /// Persists the entire list of places to local device storage.
  Future<void> savePlaces(List<Place> places) async {
    final String encoded = Place.encodeList(places);
    await _prefs.setString(_placesKey, encoded);
  }
}