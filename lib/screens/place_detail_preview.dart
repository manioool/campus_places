import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/place_storage_service.dart';
import '../widgets/rating_pill.dart';
import 'add_edit_place_screen.dart';
import 'place_detail_screen.dart';

/// Temporary screen to verify [PlaceDetailScreen] actions (Favourite, Edit,
/// Delete with confirmation) with persistent local storage.
class PlaceDetailPreviewScreen extends StatefulWidget {
  const PlaceDetailPreviewScreen({super.key});

  @override
  State<PlaceDetailPreviewScreen> createState() =>
      _PlaceDetailPreviewScreenState();
}

class _PlaceDetailPreviewScreenState extends State<PlaceDetailPreviewScreen> {
  final PlaceStorageService _storage = PlaceStorageService();
  List<Place> _places = <Place>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    final List<Place> loaded = await _storage.loadPlaces();
    if (!mounted) return;
    setState(() {
      _places = loaded;
      _loading = false;
    });
  }

  Future<void> _toggleFavourite(int placeId) async {
    final List<Place> updated = _places.map((Place p) {
      if (p.id != placeId) return p;
      return p.copyWith(isFavourite: !p.isFavourite);
    }).toList();

    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() => _places = updated);
  }

  Future<void> _editPlace(Place current) async {
    final Place? edited = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => AddEditPlaceScreen(existingPlace: current),
      ),
    );
    if (edited == null) return;

    final List<Place> updated = _places
        .map((Place p) => p.id == edited.id ? edited : p)
        .toList();

    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() => _places = updated);
  }

  Future<void> _deletePlace(int placeId) async {
    final List<Place> updated =
        _places.where((Place p) => p.id != placeId).toList();

    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() => _places = updated);
  }

  void _openDetail(Place selected) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (BuildContext context, StateSetter setDetailState) {
            final Place current = _places.firstWhere(
              (Place p) => p.id == selected.id,
              orElse: () => selected,
            );

            return PlaceDetailScreen(
              place: current,
              onToggleFavourite: () async {
                await _toggleFavourite(current.id);
                setDetailState(() {});
              },
              onEdit: () async {
                await _editPlace(current);
                setDetailState(() {});
              },
              onDeleteConfirmed: () async {
                await _deletePlace(current.id);
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feature 4: Place Detail Preview')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _places.length,
              itemBuilder: (BuildContext context, int index) {
                final Place place = _places[index];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      place.isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: place.isFavourite ? Colors.redAccent : null,
                    ),
                    title: Text(place.name),
                    subtitle: Text('${place.building} • ${place.category}'),
                    trailing: RatingPill(rating: place.rating, compact: true),
                    onTap: () => _openDetail(place),
                  ),
                );
              },
            ),
    );
  }
}