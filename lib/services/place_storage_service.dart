import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_places/models/place.dart';

/// Handles saving and loading campus places locally using SharedPreferences.
class PlaceStorageService {
  static const String _placesKey = 'campus_places_items_v1';
  static const String _seededKey = 'campus_places_seeded_v1';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  /// Default IIUM campus spots loaded on the very first app launch.
  static final List<Place> _initialPlaces = [
    const Place(
      id: 1,
      name: 'Kulliyyah Cafe',
      category: 'Cafes',
      building: 'Block A',
      location: 'KICT Ground Floor',
      rating: 4.5,
      notes: 'Quick lunch between lectures and iced coffee.',
      isFavourite: true,
    ),
    const Place(
      id: 2,
      name: 'KICT Student Lounge',
      category: 'Study Areas',
      building: 'KICT Main Block',
      location: 'Level 2',
      rating: 4.8,
      notes: 'Quiet discussion tables and power sockets.',
      isFavourite: true,
    ),
    const Place(
      id: 3,
      name: 'Central Library Quiet Zone',
      category: 'Study Areas',
      building: 'Main Library',
      location: 'Level 3 East Wing',
      rating: 4.6,
      notes: 'Best spot for exam revision and thesis drafting.',
      isFavourite: false,
    ),
    const Place(
      id: 4,
      name: 'Mahallah Courtyard Kopitiam',
      category: 'Cafes',
      building: 'Mahallah Complex',
      location: 'Central Plaza',
      rating: 4.0,
      notes: 'Open late for supper and group catch-ups.',
      isFavourite: false,
    ),
    const Place(
      id: 5,
      name: 'Sports Complex Badminton Hall',
      category: 'Recreation',
      building: 'Sports Centre',
      location: 'Court 1–4',
      rating: 4.2,
      notes: 'Good evening workout spot after classes.',
      isFavourite: false,
    ),
  ];

  /// Loads saved places from device storage, seeding starter data on first run.
  Future<List<Place>> loadPlaces() async {
    final bool alreadySeeded = await _prefs.getBool(_seededKey) ?? false;
    final String? rawJson = await _prefs.getString(_placesKey);

    // Seed initial data only once when the app is launched for the first time.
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