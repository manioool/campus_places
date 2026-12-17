import 'dart:convert';

/// Represents a single campus location in the Campus Places app.
class Place {
  final int id;
  final String name;
  final String category;
  final String building;
  final String location;
  final double rating;
  final String notes;
  final bool isFavourite;

  /// Photos for this place, stored as paths relative to the app documents
  /// directory (e.g. `place_images/1734000000000.jpg`). Relative paths keep
  /// working when iOS moves the app container after an update.
  final List<String> imagePaths;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.building,
    required this.location,
    required this.rating,
    required this.notes,
    this.isFavourite = false,
    this.imagePaths = const <String>[],
  });

  /// Creates a modified copy of this Place (useful when toggling favourites or editing).
  Place copyWith({
    int? id,
    String? name,
    String? category,
    String? building,
    String? location,
    double? rating,
    String? notes,
    bool? isFavourite,
    List<String>? imagePaths,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      building: building ?? this.building,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      isFavourite: isFavourite ?? this.isFavourite,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }

  /// Converts a Place object into a Map so it can be encoded as JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'building': building,
      'location': location,
      'rating': rating,
      'notes': notes,
      'isFavourite': isFavourite,
      'imagePaths': imagePaths,
    };
  }

  /// Reconstructs a Place object from a decoded JSON Map.
  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      building: json['building'] as String? ?? '',
      location: json['location'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 3.0,
      notes: json['notes'] as String? ?? '',
      isFavourite: json['isFavourite'] as bool? ?? false,
      // Entries saved before photos existed have no 'imagePaths' key.
      imagePaths: (json['imagePaths'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(),
    );
  }

  /// Serializes a list of Place objects into a single JSON string for storage.
  static String encodeList(List<Place> places) {
    return jsonEncode(places.map((Place place) => place.toJson()).toList());
  }

  /// Deserializes a JSON string from storage back into a List(Place);.
  static List<Place> decodeList(String encoded) {
    final List<dynamic> decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((dynamic item) => Place.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
